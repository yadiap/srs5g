defmodule Srs5g.HTTPCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import Srs5g.HTTPCase
      alias Srs5g.Client
    end
  end

  def client(bypass, opts \\ []) do
    Srs5g.Client.new(
      Keyword.merge(
        [
          base_url: "http://localhost:#{bypass.port}/graphql",
          kelulusan_url: "http://localhost:#{bypass.port}/kelulusan/api/graphql",
          sia_url: "http://localhost:#{bypass.port}/sia/api/internal",
          sia_graphql_url: "http://localhost:#{bypass.port}/sia/api/graphql"
        ],
        opts
      )
    )
  end

  def respond(bypass, body, status \\ 200, path \\ "/graphql") do
    test_pid = self()

    Bypass.stub(bypass, "POST", path, fn conn ->
      {:ok, raw, conn} = Plug.Conn.read_body(conn)

      send(
        test_pid,
        {:request, Jason.decode!(raw), Plug.Conn.get_req_header(conn, "authorization")}
      )

      send(test_pid, {:raw_request, raw})

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(status, if(is_binary(body), do: body, else: Jason.encode!(body)))
    end)
  end
end
