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

    assert_received {:request, %{"query" => "query { ok }", "variables" => %{"a" => 1}}, headers}

    assert headers == ["Bearer test-token"]
  end

  test "returns graphql errors as error", %{bypass: bypass} do
    respond(bypass, %{"errors" => [%{"message" => "Not authorized"}]})

    assert {:error, %Srs5g.Error{message: "Not authorized"}} =
             Client.graphql(client(bypass), "query { ok }")
  end

  test "errors win over data in the same response", %{bypass: bypass} do
    respond(bypass, %{
      "data" => %{"ok" => false},
      "errors" => [%{"message" => "partial failure"}]
    })

    assert {:error, %Srs5g.Error{message: "partial failure"}} =
             Client.graphql(client(bypass), "query { ok }")
  end

  test "returns error on non-encodable variables", %{bypass: bypass} do
    assert {:error, %Srs5g.Error{message: "invalid JSON request"}} =
             Client.graphql(client(bypass), "query { ok }", %{"when" => self()})
  end

  test "keeps caller headers from req_options", %{bypass: bypass} do
    Bypass.expect_once(bypass, "POST", "/graphql", fn conn ->
      assert Plug.Conn.get_req_header(conn, "x-test") == ["1"]
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer test-token"]
      Plug.Conn.resp(conn, 200, Jason.encode!(%{"data" => %{}}))
    end)

    client = client(bypass, token: "test-token", req_options: [headers: [{"x-test", "1"}]])

    assert {:ok, %{}} = Client.graphql(client, "query { ok }")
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

  test "uses built-in default urls without application config" do
    client = Client.new()

    assert client.base_url == "https://api-srs.ut.ac.id/backend-srs/api/graphql"
    assert client.kelulusan_url == "https://api-srs.ut.ac.id/kelulusan/api/graphql"
    assert client.sia_url == "https://api-sia.ut.ac.id/global-rest/api/internal"
  end
end
