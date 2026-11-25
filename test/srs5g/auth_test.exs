defmodule Srs5g.AuthTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, base_url: "http://localhost:#{bypass.port}/graphql"}
  end

  test "sends loginUser mutation and returns client with token", %{
    bypass: bypass,
    base_url: base_url
  } do
    respond(bypass, %{"data" => %{"loginUser" => "jwt-token"}})

    assert {:ok, %Srs5g.Client{token: "jwt-token"}} =
             Srs5g.login("user@example.test", "secret", base_url: base_url)

    assert_received {:request, %{"query" => query, "variables" => variables}, headers}
    assert query =~ "mutation loginUser($user: LoginPayload!)"
    assert variables == %{"user" => %{"email" => "user@example.test", "password" => "secret"}}
    assert headers == []
  end

  test "returns error when login response has no token", %{
    bypass: bypass,
    base_url: base_url
  } do
    respond(bypass, %{"data" => %{"loginUser" => nil}})

    assert {:error, %Srs5g.Error{}} =
             Srs5g.login("user@example.test", "secret", base_url: base_url)
  end
end
