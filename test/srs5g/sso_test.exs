defmodule Srs5g.SsoTest do
  use ExUnit.Case, async: true

  @device_url "/oauth2/v2.0/devicecode"
  @token_url "/oauth2/v2.0/token"

  setup do
    bypass = Bypass.open()

    opts = [
      device_code_url: "http://localhost:#{bypass.port}#{@device_url}",
      token_url: "http://localhost:#{bypass.port}#{@token_url}",
      client_id: "test-client",
      scope: "api://test/access_as_user",
      sleep: fn _ms -> :ok end
    ]

    {:ok, bypass: bypass, opts: opts}
  end

  test "start_device_flow posts client_id and scope and returns the device map", %{
    bypass: bypass,
    opts: opts
  } do
    stub_form(bypass, @device_url, %{
      "device_code" => "device-code-1",
      "user_code" => "ABCD-1234",
      "verification_uri" => "https://example.test/device",
      "expires_in" => 900,
      "interval" => 5
    })

    assert {:ok, device} = Srs5g.Sso.start_device_flow(opts)
    assert device["device_code"] == "device-code-1"
    assert device["user_code"] == "ABCD-1234"
    assert_received {:form, body}
    assert body["client_id"] == "test-client"
    assert body["scope"] == "api://test/access_as_user"
  end

  test "wait_for_token keeps polling while authorization is pending", %{
    bypass: bypass,
    opts: opts
  } do
    device = %{"device_code" => "device-code-1", "interval" => 1, "expires_in" => 60}

    stub_form_sequence(bypass, @token_url, [
      {400, %{"error" => "authorization_pending"}},
      {400, %{"error" => "slow_down"}},
      {200, %{"access_token" => "ms-token", "token_type" => "Bearer"}}
    ])

    assert {:ok, %{"access_token" => "ms-token"}} = Srs5g.Sso.wait_for_token(device, opts)
    assert_received {:form, body}
    assert body["grant_type"] == "urn:ietf:params:oauth:grant-type:device_code"
    assert body["device_code"] == "device-code-1"
  end

  test "wait_for_token treats a 400 authorization_pending as pending", %{
    bypass: bypass,
    opts: opts
  } do
    device = %{"device_code" => "device-code-1", "interval" => 1, "expires_in" => 60}

    stub_form_sequence(bypass, @token_url, [
      {400, %{"error" => "authorization_pending"}},
      {200, %{"access_token" => "ms-token"}}
    ])

    assert {:ok, %{"access_token" => "ms-token"}} = Srs5g.Sso.wait_for_token(device, opts)
  end

  test "wait_for_token falls back to the default interval for a non-numeric value", %{
    bypass: bypass,
    opts: opts
  } do
    device = %{"device_code" => "device-code-1", "interval" => "soon", "expires_in" => 60}
    stub_form(bypass, @token_url, %{"access_token" => "ms-token"})

    assert {:ok, %{"access_token" => "ms-token"}} = Srs5g.Sso.wait_for_token(device, opts)
  end

  test "wait_for_token returns an error when authorization is declined", %{
    bypass: bypass,
    opts: opts
  } do
    device = %{"device_code" => "device-code-1", "interval" => 1, "expires_in" => 60}

    stub_form(
      bypass,
      @token_url,
      {400,
       %{
         "error" => "authorization_declined",
         "error_description" => "AADSTS70000: declined"
       }}
    )

    assert {:error, %Srs5g.Error{message: message}} = Srs5g.Sso.wait_for_token(device, opts)
    assert message =~ "authorization_declined"
    assert message =~ "AADSTS70000"
  end

  test "wait_for_token returns a clean error for a non-JSON body", %{bypass: bypass, opts: opts} do
    device = %{"device_code" => "device-code-1", "interval" => 1, "expires_in" => 60}
    stub_raw(bypass, @token_url, "<html>proxy</html>")

    assert {:error, %Srs5g.Error{}} = Srs5g.Sso.wait_for_token(device, opts)
  end

  test "wait_for_token stops at expires_in instead of polling forever", %{
    bypass: bypass,
    opts: opts
  } do
    device = %{"device_code" => "device-code-1", "interval" => 1, "expires_in" => 0}
    stub_form(bypass, @token_url, %{"error" => "authorization_pending"})

    assert {:error, %Srs5g.Error{message: message}} = Srs5g.Sso.wait_for_token(device, opts)
    assert message =~ "expired_token"
  end

  test "login_sso exchanges the Microsoft token for an SRS token", %{bypass: bypass, opts: opts} do
    stub_form(bypass, @device_url, %{
      "device_code" => "device-code-1",
      "user_code" => "ABCD-1234",
      "verification_uri" => "https://example.test/device",
      "expires_in" => 900,
      "interval" => 1
    })

    stub_form(bypass, @token_url, %{"access_token" => "ms-token"})

    test_pid = self()

    Bypass.stub(bypass, "POST", "/graphql", fn conn ->
      {:ok, raw, conn} = Plug.Conn.read_body(conn)

      send(
        test_pid,
        {:graphql, Jason.decode!(raw), Plug.Conn.get_req_header(conn, "authorization")}
      )

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"data" => %{"loginSso" => "srs-token"}}))
    end)

    opts =
      opts ++
        [
          base_url: "http://localhost:#{bypass.port}/graphql",
          on_prompt: fn device -> send(test_pid, {:prompt, device["user_code"]}) end
        ]

    assert {:ok, %Srs5g.Client{token: "srs-token"}} = Srs5g.login_sso(opts)
    assert_received {:prompt, "ABCD-1234"}
    assert_received {:graphql, %{"query" => query}, ["Bearer ms-token"]}
    assert query =~ "loginSso"
  end

  test "login_sso returns an error when loginSso has no token", %{bypass: bypass, opts: opts} do
    stub_form(bypass, @device_url, %{
      "device_code" => "device-code-1",
      "user_code" => "ABCD-1234",
      "verification_uri" => "https://example.test/device",
      "expires_in" => 900,
      "interval" => 1
    })

    stub_form(bypass, @token_url, %{"access_token" => "ms-token"})

    Bypass.stub(bypass, "POST", "/graphql", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"data" => %{"loginSso" => nil}}))
    end)

    opts =
      opts ++
        [
          base_url: "http://localhost:#{bypass.port}/graphql",
          on_prompt: fn _device -> :ok end
        ]

    assert {:error, %Srs5g.Error{}} = Srs5g.login_sso(opts)
  end

  test "login_sso prints the code when no on_prompt is given", %{bypass: bypass, opts: opts} do
    stub_form(bypass, @device_url, %{
      "device_code" => "device-code-1",
      "user_code" => "ABCD-1234",
      "verification_uri" => "https://example.test/device",
      "expires_in" => 900,
      "interval" => 1
    })

    stub_form(bypass, @token_url, %{"access_token" => "ms-token"})

    Bypass.stub(bypass, "POST", "/graphql", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"data" => %{"loginSso" => "srs-token"}}))
    end)

    opts = opts ++ [base_url: "http://localhost:#{bypass.port}/graphql"]

    output = ExUnit.CaptureIO.capture_io(fn -> Srs5g.login_sso(opts) end)
    assert output =~ "ABCD-1234"
    assert output =~ "https://example.test/device"
  end

  defp stub_form(bypass, path, body) do
    stub_form_sequence(bypass, path, [body])
  end

  defp stub_form_sequence(bypass, path, responses) do
    agent = start_supervised!({Agent, fn -> responses end}, id: make_ref())
    test_pid = self()

    Bypass.stub(bypass, "POST", path, fn conn ->
      {:ok, raw, conn} = Plug.Conn.read_body(conn)
      send(test_pid, {:form, URI.decode_query(raw)})

      {status, body} =
        Agent.get_and_update(agent, fn
          [last] -> {last, [last]}
          [head | rest] -> {head, rest}
        end)
        |> case do
          {status, body} -> {status, body}
          body -> {200, body}
        end

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(status, Jason.encode!(body))
    end)
  end

  defp stub_raw(bypass, path, body) do
    Bypass.stub(bypass, "POST", path, fn conn ->
      conn |> Plug.Conn.put_resp_content_type("text/html") |> Plug.Conn.resp(200, body)
    end)
  end
end
