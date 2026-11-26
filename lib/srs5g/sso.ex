defmodule Srs5g.Sso do
  @moduledoc """
  Microsoft identity platform device code flow for SRS5G SSO.

  `Srs5g.login_sso/1` uses this module. Call it directly only if you want the
  Microsoft tokens without an SRS session.

  The device code flow works for public clients with no secret and no redirect
  URI, so it needs no change to the app registration. The user opens
  `verification_uri` in any browser and types `user_code`.

  Defaults come from the SRS5G web app and can be overridden per call or with
  `:srs5g` application config:

    * `:sso_client_id` - the public client ID
    * `:sso_authority` - `https://login.microsoftonline.com/common`
    * `:sso_scope` - the UT API scope plus `openid profile offline_access`

  Microsoft may disable device code on the app registration at any time. If it
  does, the token endpoint returns an OAuth error and these functions return
  `{:error, %Srs5g.Error{}}`.
  """

  alias Srs5g.Error

  @default_client_id "672c6df9-86ef-4a17-8d65-2eb769e82de9"
  @default_authority "https://login.microsoftonline.com/common"

  @default_scope "api://76107c8b-d45c-4cf9-a843-1d3e9031e5f6/access_as_user openid profile offline_access"

  @device_path "/oauth2/v2.0/devicecode"
  @token_path "/oauth2/v2.0/token"
  @device_grant "urn:ietf:params:oauth:grant-type:device_code"

  @doc """
  Starts a device code flow.

  Returns the decoded device authorization response, with `"device_code"`,
  `"user_code"`, `"verification_uri"`, `"expires_in"`, and `"interval"`.

  Options: `:client_id`, `:scope`, `:authority`, `:device_code_url`,
  `:token_url`, `:req_options`.
  """
  @spec start_device_flow(keyword()) :: {:ok, map()} | {:error, Error.t()}
  def start_device_flow(opts \\ []) do
    form = [
      client_id: setting(opts, :client_id, :sso_client_id, @default_client_id),
      scope: setting(opts, :scope, :sso_scope, @default_scope)
    ]

    case post(device_code_url(opts), form, opts) do
      {:ok, %{"device_code" => code} = body} when is_binary(code) ->
        {:ok, body}

      {:ok, body} ->
        {:error, Error.new(error_message(body) || "unexpected device code response")}

      {:error, error} ->
        {:error, error}
    end
  end

  @doc """
  Polls the token endpoint until the user finishes signing in.

  Returns the decoded token response, which contains `"access_token"`. The
  response may also contain `"refresh_token"` and `"id_token"`.

  Polls every `"interval"` seconds from the device response, and five seconds
  longer after `"slow_down"`. Stops with an error at `"expires_in"`, or when
  Microsoft reports any error other than `authorization_pending` and
  `slow_down`.

  Options: `:client_id`, `:authority`, `:device_code_url`, `:token_url`,
  `:req_options`, and `:sleep`, a `fun/1` taking milliseconds. `:sleep`
  defaults to `&Process.sleep/1` and exists so tests do not wait.
  """
  @spec wait_for_token(map(), keyword()) :: {:ok, map()} | {:error, Error.t()}
  def wait_for_token(device, opts \\ []) do
    interval = integer(device["interval"], 5)
    expires_in = integer(device["expires_in"], 900)
    sleep = Keyword.get(opts, :sleep, &Process.sleep/1)
    deadline = System.monotonic_time(:millisecond) + expires_in * 1000

    poll(device, opts, interval, deadline, sleep)
  end

  defp poll(device, opts, interval, deadline, sleep) do
    if System.monotonic_time(:millisecond) >= deadline do
      {:error, Error.new("expired_token: device code expired")}
    else
      case request_token(device, opts) do
        {:ok, body} ->
          {:ok, body}

        {:pending, :slow_down} ->
          sleep.(interval * 1000)
          poll(device, opts, interval + 5, deadline, sleep)

        {:pending, _} ->
          sleep.(interval * 1000)
          poll(device, opts, interval, deadline, sleep)

        {:error, error} ->
          {:error, error}
      end
    end
  end

  defp request_token(device, opts) do
    form = [
      grant_type: @device_grant,
      client_id: setting(opts, :client_id, :sso_client_id, @default_client_id),
      device_code: device["device_code"]
    ]

    case post(token_url(opts), form, opts) do
      {:ok, %{"access_token" => token} = body} when is_binary(token) ->
        {:ok, body}

      {:ok, %{"error" => "authorization_pending"}} ->
        {:pending, :pending}

      {:ok, %{"error" => "slow_down"}} ->
        {:pending, :slow_down}

      {:ok, %{"error" => code} = body} ->
        {:error, Error.new(oauth_message(code, body))}

      {:ok, _body} ->
        {:error, Error.new("unexpected token response")}

      {:error, %Error{errors: %{"error" => code}} = error} when is_binary(code) ->
        oauth_error(code, error)

      {:error, error} ->
        {:error, error}
    end
  end

  # Microsoft answers a pending or slow_down poll with HTTP 400, not 200.
  defp oauth_error("authorization_pending", _error), do: {:pending, :pending}
  defp oauth_error("slow_down", _error), do: {:pending, :slow_down}
  defp oauth_error(_code, error), do: {:error, error}

  defp post(url, form, opts) do
    request = Req.new(Keyword.get(opts, :req_options, []))

    case Req.post(request, url: url, form: form) do
      {:ok, %Req.Response{status: status, body: body}} when status in 200..299 ->
        {:ok, decode(body)}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, oauth_error_from_response(status, decode(body))}

      {:error, exception} ->
        {:error, Error.new(exception)}
    end
  end

  defp oauth_error_from_response(status, %{"error" => code} = body) when is_binary(code) do
    %Error{message: oauth_message(code, body), status: status, errors: body}
  end

  defp oauth_error_from_response(status, body), do: Error.from_response(status, body)

  defp decode(body) when is_map(body), do: body

  defp decode(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, decoded} when is_map(decoded) -> decoded
      _other -> %{}
    end
  end

  defp decode(_body), do: %{}

  defp error_message(%{"error" => code} = body), do: oauth_message(code, body)
  defp error_message(_body), do: nil

  defp oauth_message(code, body) do
    case body["error_description"] do
      description when is_binary(description) and description != "" -> "#{code}: #{description}"
      _other -> to_string(code)
    end
  end

  defp setting(opts, opt_key, config_key, default) do
    Keyword.get(opts, opt_key) || Application.get_env(:srs5g, config_key, default)
  end

  defp device_code_url(opts) do
    Keyword.get(opts, :device_code_url) || authority(opts) <> @device_path
  end

  defp token_url(opts) do
    Keyword.get(opts, :token_url) || authority(opts) <> @token_path
  end

  defp authority(opts), do: setting(opts, :authority, :sso_authority, @default_authority)

  defp integer(value, _default) when is_integer(value), do: value

  defp integer(value, default) when is_binary(value) do
    case Integer.parse(value) do
      {integer, ""} -> integer
      _other -> default
    end
  end

  defp integer(_value, default), do: default
end
