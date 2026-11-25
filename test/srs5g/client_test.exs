defmodule Srs5g.ClientTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass}
  end

  test "posts query and variables as JSON with bearer token", %{bypass: bypass} do
    respond(bypass, %{"data" => %{"ok" => true}})
    client = client(bypass, token: "test-token")

    assert {:ok, %{"ok" => true}} =
             Client.graphql(client, "query { ok }", %{"a" => 1})

    assert_received {:request, %{"query" => "query { ok }", "variables" => %{"a" => 1}},
                     headers}

    assert headers == ["Bearer test-token"]
  end

  test "returns graphql errors as error", %{bypass: bypass} do
    respond(bypass, %{"errors" => [%{"message" => "Not authorized"}]})

    assert {:error, %Srs5g.Error{message: "Not authorized"}} =
             Client.graphql(client(bypass), "query { ok }")
  end

  test "returns http errors with status", %{bypass: bypass} do
    respond(bypass, %{"message" => "boom"}, 500)

    assert {:error, %Srs5g.Error{status: 500}} = Client.graphql(client(bypass), "query { ok }")
  end

  test "returns error on non-JSON body", %{bypass: bypass} do
    respond(bypass, "<html>bad gateway</html>")

    assert {:error, %Srs5g.Error{}} = Client.graphql(client(bypass), "query { ok }")
  end

  test "uses kelulusan url when endpoint is :kelulusan", %{bypass: bypass} do
    Bypass.expect_once(bypass, "POST", "/kelulusan/api/graphql", fn conn ->
      Plug.Conn.resp(conn, 200, Jason.encode!(%{"data" => %{"ok" => true}}))
    end)

    assert {:ok, %{"ok" => true}} =
             Client.graphql(client(bypass), "query { ok }", %{}, endpoint: :kelulusan)
  end

  test "inspect hides the token", %{bypass: bypass} do
    refute inspect(client(bypass, token: "super-secret")) =~ "super-secret"
  end
end