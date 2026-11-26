defmodule Srs5g.CatalogTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass}
  end

  test "operations/0 lists every catalogued operation" do
    ops = Srs5g.Catalog.operations()

    assert length(ops) > 1000
    assert Enum.all?(ops, &(&1["kind"] in ["query", "mutation"]))
    assert Enum.all?(ops, &is_binary(&1["doc"]))
    assert Enum.all?(ops, &is_map(&1["hosts"]))
  end

  test "names/1 filters by kind" do
    queries = Srs5g.Catalog.names(:query)
    mutations = Srs5g.Catalog.names(:mutation)

    assert "getAllFakultas" in queries
    assert "loginUser" in mutations
    refute "loginUser" in queries
  end

  test "fetch/2 returns a query with its hosts and variables" do
    assert {:ok, op} = Srs5g.Catalog.fetch("getAllFakultas")
    assert op["kind"] == "query"
    assert op["hosts"] == %{"srs" => "ok"}
    assert "limit:Int!" in op["vars"]
    assert op["doc"] =~ "getAllFakultas"
  end

  test "fetch/2 reports an unknown operation" do
    assert {:error, %Srs5g.Error{message: message}} = Srs5g.Catalog.fetch("tidakAda")
    assert message =~ "unknown query operation"
  end

  test "fetch/2 resolves a mutation and an any-kind lookup" do
    assert {:ok, %{"kind" => "mutation"}} = Srs5g.Catalog.fetch("loginUser", "mutation")
    assert {:ok, %{"kind" => "mutation"}} = Srs5g.Catalog.fetch("loginUser", :any)
    assert {:error, %Srs5g.Error{}} = Srs5g.Catalog.fetch("loginUser")
  end

  test "endpoint_for/1 prefers the first host with an ok document" do
    assert Srs5g.Catalog.endpoint_for(%{"hosts" => %{"srs" => "ok"}}) == :main
    assert Srs5g.Catalog.endpoint_for(%{"hosts" => %{"kelulusan" => "ok"}}) == :kelulusan
    assert Srs5g.Catalog.endpoint_for(%{"hosts" => %{"sia" => "ok"}}) == :sia
  end

  test "endpoint_for/1 falls back to the first host when no document is ok" do
    assert Srs5g.Catalog.endpoint_for(%{"hosts" => %{"sia" => "stale", "srs" => "template"}}) ==
             :sia
  end

  test "run/4 sends the catalogued document to the catalogued host", %{bypass: bypass} do
    respond(bypass, %{"data" => %{"getAllFakultas" => %{"data" => []}}})

    assert {:ok, %{"getAllFakultas" => _}} =
             Srs5g.Catalog.run(client(bypass), "getAllFakultas", %{"limit" => 1, "skip" => 0})

    assert_received {:request, %{"query" => query, "variables" => variables}, []}
    assert query =~ "getAllFakultas"
    assert variables == %{"limit" => 1, "skip" => 0}
  end

  test "run/4 uses the sia host for a sia-only operation", %{bypass: bypass} do
    respond(bypass, %{"data" => %{"getGradeRecordsPpg" => %{}}}, 200, "/sia/api/graphql")

    assert {:ok, _} =
             Srs5g.Catalog.run(client(bypass), "getGradeRecordsPpg", %{
               "noIdentitas" => "000000000"
             })

    assert_received {:request, %{"query" => query}, []}
    assert query =~ "getGradeRecordsPpg"
  end

  test "run/4 accepts an endpoint override for a field that exists on both hosts", %{
    bypass: bypass
  } do
    respond(bypass, %{"data" => %{"cekBentrokAllBill" => %{}}}, 200, "/sia/api/graphql")

    assert {:ok, _} =
             Srs5g.Catalog.run(client(bypass), "cekBentrokAllBill", %{}, endpoint: :sia)

    assert_received {:request, _, _}
  end

  test "run/4 refuses a stale document on the chosen host without a request" do
    # getAllAgama validates on srs but its sia document uses a removed field.
    assert {:error, %Srs5g.Error{message: message}} =
             Srs5g.Catalog.run(Srs5g.Client.new(), "getAllAgama", %{}, endpoint: :sia)

    assert message =~ "stale"
  end

  test "run/4 refuses an operation that does not exist on the chosen host" do
    assert {:error, %Srs5g.Error{message: message}} =
             Srs5g.Catalog.run(Srs5g.Client.new(), "getAllFakultas", %{}, endpoint: :sia)

    assert message =~ "fill the placeholders"
  end

  test "run/4 returns an error for an unknown operation without a request" do
    assert {:error, %Srs5g.Error{}} = Srs5g.Catalog.run(Srs5g.Client.new(), "tidakAda")
  end
end
