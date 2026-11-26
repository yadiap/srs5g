defmodule Srs5g.Catalog do
  @moduledoc """
  Registry of every GraphQL operation the SRS5G web app sends.

  The operations were extracted from the production web bundle and are bundled
  in `priv/graphql_catalog.json`. Every query document was validated against
  the live schema. Mutations were not, because running one would write data.

  Use this module for operations `Srs5g` has no function for:

      {:ok, op} = Srs5g.Catalog.fetch("getAllFakultas")
      {:ok, data} = Srs5g.Catalog.run(client, "getAllFakultas", %{"limit" => 10, "skip" => 0})

  Prefer a function in `Srs5g` or `Srs5g.Sia` when one exists: it documents its
  own parameters and is covered by tests.

  ## Endpoints

  Each entry lists the hosts where the field exists, out of `"srs"`,
  `"kelulusan"`, and `"sia"`. Some field names exist on both `"srs"` and
  `"sia"` with different return types; `run/4` uses the first host whose
  document is `"ok"` unless `:endpoint` says otherwise.

  ## Document status

  Each host maps to the status of the stored document:

    * `"ok"` - validated against the live schema; `run/4` works
    * `"stale"` - the field exists but the document uses a field or argument
      the schema no longer has
    * `"template"` - the web app built the document with string interpolation,
      so placeholders must be filled by hand before sending
    * `"unverified"` - a mutation; never sent during validation
  """

  alias Srs5g.{Client, Error}

  @catalog_path Path.expand("../../priv/graphql_catalog.json", __DIR__)
  @external_resource @catalog_path

  @catalog @catalog_path |> File.read!() |> Jason.decode!()
  @by_key Map.new(@catalog, fn op -> {{op["kind"], op["name"]}, op} end)

  @endpoints %{"srs" => :main, "kelulusan" => :kelulusan, "sia" => :sia}

  @typedoc """
  One catalog entry.

    * `"name"` - GraphQL field name
    * `"kind"` - `"query"` or `"mutation"`
    * `"hosts"` - map of host to document status, for example
      `%{"srs" => "ok"}`
    * `"vars"` - variable declarations, for example `["limit:Int!", "skip:Int!"]`
    * `"doc"` - the GraphQL document, verbatim from the web bundle
  """
  @type operation :: %{
          String.t() => term()
        }

  @doc """
  Lists every operation, sorted by kind then name.
  """
  @spec operations() :: [operation()]
  def operations, do: @catalog

  @doc """
  Lists operation names, optionally filtered to `:query` or `:mutation`.
  """
  @spec names(:query | :mutation | nil) :: [String.t()]
  def names(kind \\ nil) do
    @catalog
    |> Enum.filter(&(kind == nil or &1["kind"] == Atom.to_string(kind)))
    |> Enum.map(& &1["name"])
  end

  @doc """
  Finds one operation by name.

  `kind` is `"query"` (default), `"mutation"`, or `:any`. Returns
  `{:error, %Srs5g.Error{}}` when the name is unknown.
  """
  @spec fetch(String.t(), String.t() | :any) :: {:ok, operation()} | {:error, Error.t()}
  def fetch(name, kind \\ "query")

  def fetch(name, :any) do
    case Enum.find(@catalog, &(&1["name"] == name)) do
      nil -> {:error, Error.new("unknown operation: #{name}")}
      op -> {:ok, op}
    end
  end

  def fetch(name, kind) when is_binary(kind) or is_atom(kind) do
    key = {to_string(kind), name}

    case Map.fetch(@by_key, key) do
      {:ok, op} -> {:ok, op}
      :error -> {:error, Error.new("unknown #{kind} operation: #{name}")}
    end
  end

  @doc """
  Sends a catalogued operation.

  `opts` accepts `:kind` (`"query"` by default, or `"mutation"`) and
  `:endpoint` (`:main`, `:kelulusan`, or `:sia`) to override the host the
  catalog picks.

  Returns `{:ok, data}` or `{:error, %Srs5g.Error{}}`, like
  `Srs5g.Client.graphql/4`. Returns an error without a request when the stored
  document cannot work: `"stale"` documents use schema fields that no longer
  exist, and `"template"` documents still hold placeholders.
  """
  @spec run(Client.t(), String.t(), map(), keyword()) ::
          {:ok, map() | nil} | {:error, Error.t()}
  def run(%Client{} = client, name, variables \\ %{}, opts \\ []) do
    with {:ok, op} <- fetch(name, Keyword.get(opts, :kind, "query")),
         endpoint = Keyword.get(opts, :endpoint) || endpoint_for(op),
         :ok <- check_status(op, endpoint) do
      Client.graphql(client, op["doc"], variables, endpoint: endpoint)
    end
  end

  defp check_status(op, endpoint) do
    host = host_name(endpoint)

    case Map.get(op["hosts"], host) do
      status when status in ["ok", "unverified"] ->
        :ok

      status ->
        {:error,
         Error.new(
           "#{op["name"]} on #{host} is #{status}; " <>
             "fill the placeholders or update the document before sending"
         )}
    end
  end

  defp host_name(:main), do: "srs"
  defp host_name(:kelulusan), do: "kelulusan"
  defp host_name(:sia), do: "sia"

  @doc """
  Returns the endpoint the catalog prefers for one operation.

  Picks the first host whose document is `"ok"`, otherwise the first host.
  """
  @spec endpoint_for(operation()) :: :main | :kelulusan | :sia
  def endpoint_for(op) do
    hosts = op["hosts"]

    host =
      Enum.find(Map.keys(hosts), &(hosts[&1] == "ok")) ||
        hosts |> Map.keys() |> List.first()

    Map.get(@endpoints, host, :main)
  end
end
