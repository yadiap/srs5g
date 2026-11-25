defmodule Srs5g do
  @moduledoc """
  Client for the SRS5G GraphQL API.

  Log in first, then pass the returned client to the query functions:

      {:ok, client} = Srs5g.login(email, password)
      {:ok, page} = Srs5g.search_data_validasi(client, %{"tahap" => 1})

  Responses are raw decoded maps with string keys. The API mixes camelCase and
  snake_case field names; this library does not rename them.
  """

  alias Srs5g.{Client, Error}

  @login_query "mutation loginUser($user: LoginPayload!) { loginUser(user: $user) }"

  @doc """
  Logs in with `loginUser` and returns a client carrying the bearer token.

  There is no refresh mutation. Call this again when a request returns 401.
  """
  @spec login(String.t(), String.t(), keyword()) :: {:ok, Client.t()} | {:error, Error.t()}
  def login(email, password, opts \\ []) do
    client =
      Client.new(
        Keyword.take(opts, [:base_url, :kelulusan_url, :sia_url, :req_options])
      )

    case Client.graphql(client, @login_query, %{
           "user" => %{"email" => email, "password" => password}
         }) do
      {:ok, %{"loginUser" => token}} when is_binary(token) ->
        {:ok, %{client | token: token}}

      {:ok, _response} ->
        {:error, Error.new("unexpected login response")}

      {:error, error} ->
        {:error, error}
    end
  end
end