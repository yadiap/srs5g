defmodule Srs5g.Client do
  @moduledoc """
  HTTP transport for the SRS5G GraphQL and api-sia endpoints.
  """

  alias Srs5g.Error

  @derive {Inspect, except: [:token]}
  defstruct [:token, :base_url, :kelulusan_url, :sia_url, req_options: []]

  @type t :: %__MODULE__{
          token: String.t() | nil,
          base_url: String.t() | nil,
          kelulusan_url: String.t() | nil,
          sia_url: String.t() | nil,
          req_options: keyword()
        }

  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    %__MODULE__{
      token: Keyword.get(opts, :token),
      base_url: opts[:base_url] || Application.get_env(:srs5g, :base_url),
      kelulusan_url: opts[:kelulusan_url] || Application.get_env(:srs5g, :kelulusan_url),
      sia_url: opts[:sia_url] || Application.get_env(:srs5g, :sia_url),
      req_options: Keyword.get(opts, :req_options, [])
    }
  end

  @spec graphql(t(), String.t(), map(), keyword()) :: {:ok, map() | nil} | {:error, Error.t()}
  def graphql(%__MODULE__{} = client, query, variables \\ %{}, opts \\ []) do
    url = endpoint_url(client, Keyword.get(opts, :endpoint, :main))

    case Req.post(request(client), url: url, json: %{query: query, variables: variables}) do
      {:ok, %Req.Response{status: status, body: body}} when status in 200..299 ->
        decode(body)

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, Error.from_response(status, body)}

      {:error, exception} ->
        {:error, Error.new(exception)}
    end
  end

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

  defp endpoint_url(client, :main), do: client.base_url
  defp endpoint_url(client, :kelulusan), do: client.kelulusan_url

  defp request(client) do
    Req.new(
      Keyword.merge(
        [retry: false, receive_timeout: 60_000],
        client.req_options
      )
      |> with_auth(client.token)
    )
  end

  defp with_auth(opts, nil), do: opts

  defp with_auth(opts, token),
    do: Keyword.put(opts, :headers, [{"authorization", "Bearer #{token}"}])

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
