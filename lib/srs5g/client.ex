defmodule Srs5g.Client do
  @moduledoc """
  HTTP transport for the SRS5G GraphQL and api-sia endpoints.
  """

  alias Srs5g.Error

  @default_base_url "https://api-srs.ut.ac.id/backend-srs/api/graphql"
  @default_kelulusan_url "https://api-srs.ut.ac.id/kelulusan/api/graphql"
  @default_sia_url "https://api-sia.ut.ac.id/global-rest/api/internal"
  @default_sia_graphql_url "https://api-sia.ut.ac.id/backend-sia/api/graphql"

  @derive {Inspect, except: [:token]}
  defstruct [:token, :base_url, :kelulusan_url, :sia_url, :sia_graphql_url, req_options: []]

  @type t :: %__MODULE__{
          token: String.t() | nil,
          base_url: String.t(),
          kelulusan_url: String.t(),
          sia_url: String.t(),
          sia_graphql_url: String.t(),
          req_options: keyword()
        }

  @doc """
  Builds a client.

  Options:

    * `:token` - bearer token; `nil` sends no authorization header
    * `:base_url` - main GraphQL URL
    * `:kelulusan_url` - kelulusan GraphQL URL
    * `:sia_url` - api-sia base URL for REST downloads
    * `:sia_graphql_url` - api-sia GraphQL URL; a different schema from `:base_url`
    * `:req_options` - keyword passed to every `Req` request

  URLs fall back to the built-in SRS defaults, then to `:srs5g` application
  config when set.
  """
  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    %__MODULE__{
      token: Keyword.get(opts, :token),
      base_url: opts[:base_url] || default(:base_url, @default_base_url),
      kelulusan_url: opts[:kelulusan_url] || default(:kelulusan_url, @default_kelulusan_url),
      sia_url: opts[:sia_url] || default(:sia_url, @default_sia_url),
      sia_graphql_url:
        opts[:sia_graphql_url] || default(:sia_graphql_url, @default_sia_graphql_url),
      req_options: Keyword.get(opts, :req_options, [])
    }
  end

  @doc """
  Sends a GraphQL document and variables as JSON.

  `opts` accepts `:endpoint`, one of `:main` (default), `:kelulusan`, or
  `:sia`. `:sia` is a separate schema on a separate host; a field that exists on
  both can return different types.

  Returns `{:ok, data}` with the decoded `data` object. A response containing
  GraphQL `errors` returns `{:error, %Srs5g.Error{}}` even on HTTP 200. HTTP and
  transport failures also return `{:error, %Srs5g.Error{}}`.

  GraphQL POSTs never retry automatically. Variables that cannot be JSON
  encoded return `{:error, %Srs5g.Error{}}` without a request.
  """
  @spec graphql(t(), String.t(), map(), keyword()) :: {:ok, map() | nil} | {:error, Error.t()}
  def graphql(%__MODULE__{} = client, query, variables \\ %{}, opts \\ []) do
    url = endpoint_url(client, Keyword.get(opts, :endpoint, :main))
    payload = %{query: query, variables: variables}

    with {:ok, body} <- encode(payload) do
      request = request(client, retry: false)

      case Req.post(request,
             url: url,
             body: body,
             headers: [{"content-type", "application/json"}]
           ) do
        {:ok, %Req.Response{status: status, body: body}} when status in 200..299 ->
          decode(body)

        {:ok, %Req.Response{status: status, body: body}} ->
          {:error, Error.from_response(status, body)}

        {:error, exception} ->
          {:error, Error.new(exception)}
      end
    end
  end

  @doc """
  Sends a GET request to `url`.

  `opts` are passed to `Req.get/2`; `:params` adds query parameters. Used for
  api-sia downloads. Returns `{:ok, %Req.Response{}}` on 2xx and an error tuple
  otherwise. GET requests keep Req's normal safe retry.
  """
  @spec get(t(), String.t(), keyword()) :: {:ok, Req.Response.t()} | {:error, Error.t()}
  def get(%__MODULE__{} = client, url, opts \\ []) do
    case Req.get(request(client), Keyword.merge([url: url], opts)) do
      {:ok, %Req.Response{status: status} = response} when status in 200..299 ->
        {:ok, response}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, Error.from_response(status, body)}

      {:error, exception} ->
        {:error, Error.new(exception)}
    end
  end

  defp default(key, fallback), do: Application.get_env(:srs5g, key, fallback)

  defp endpoint_url(client, :main), do: client.base_url
  defp endpoint_url(client, :kelulusan), do: client.kelulusan_url
  defp endpoint_url(client, :sia), do: client.sia_graphql_url

  defp request(client, opts \\ []) do
    [receive_timeout: 60_000]
    |> Keyword.merge(opts)
    |> Keyword.merge(client.req_options)
    |> with_auth(client.token)
    |> Req.new()
  end

  defp with_auth(opts, nil), do: opts

  defp with_auth(opts, token) do
    headers = [{"authorization", "Bearer #{token}"} | Keyword.get(opts, :headers, [])]
    Keyword.put(opts, :headers, headers)
  end

  defp encode(payload) do
    case Jason.encode(payload) do
      {:ok, body} -> {:ok, body}
      {:error, _error} -> {:error, Error.new("invalid JSON request")}
    end
  end

  defp decode(body) when is_map(body) do
    cond do
      is_list(body["errors"]) and body["errors"] != [] -> {:error, Error.new(body["errors"])}
      Map.has_key?(body, "data") -> {:ok, body["data"]}
      true -> {:error, Error.new("missing data in response")}
    end
  end

  defp decode(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, decoded} -> decode(decoded)
      {:error, _} -> {:error, Error.new("invalid JSON response")}
    end
  end

  defp decode(_body), do: {:error, Error.new("unexpected response body")}
end
