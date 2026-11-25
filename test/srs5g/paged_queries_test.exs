defmodule Srs5g.PagedQueriesTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, client: client(bypass, token: "token")}
  end

  test "data_pribadi_valid/2 sends pagination defaults and selection", %{
    bypass: bypass,
    client: client
  } do
    respond(bypass, %{"data" => %{"getDataPribadiValid" => %{"totalItems" => 0}}})

    assert {:ok, %{"getDataPribadiValid" => %{"totalItems" => 0}}} =
             Srs5g.data_pribadi_valid(client)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query getDataPribadiValid"
    assert query =~ "dataPribadiInfoUt"
    assert variables == %{"limit" => 10, "skip" => 0, "search" => "", "sort" => nil, "tahap" => 1}
  end

  test "data_pribadi_valid/2 lets caller override params", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getDataPribadiValid" => %{}}})

    assert {:ok, _} = Srs5g.data_pribadi_valid(client, %{"tahap" => 2, "skip" => 20})
    assert_received {:request, %{"variables" => variables}, _headers}
    assert variables["tahap"] == 2
    assert variables["skip"] == 20
  end

  test "search_data_validasi/2 sends required variables", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"searchDataValidasi" => %{"totalPages" => 1}}})

    assert {:ok, %{"searchDataValidasi" => %{"totalPages" => 1}}} =
             Srs5g.search_data_validasi(client)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query searchDataValidasi"
    assert query =~ "dpSementaraInfoPokjar"

    assert variables == %{
             "search" => "",
             "limit" => 10,
             "skip" => 0,
             "sort" => nil,
             "tahap" => 1,
             "laporan" => true
           }
  end

  test "search_data_validasi/2 lets caller override params", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"searchDataValidasi" => %{}}})

    assert {:ok, _} =
             Srs5g.search_data_validasi(client, %{"laporan" => false, "limit" => 50})

    assert_received {:request, %{"variables" => variables}, _headers}
    assert variables["laporan"] == false
    assert variables["limit"] == 50
  end

  test "paged queries accept atom-keyed params without duplicate keys", %{
    bypass: bypass,
    client: client
  } do
    respond(bypass, %{"data" => %{"searchDataValidasi" => %{}}})

    assert {:ok, _} = Srs5g.search_data_validasi(client, %{limit: 5})
    assert_received {:request, %{"variables" => variables}, _headers}
    assert variables["limit"] == 5
    assert map_size(variables) == 6
    assert_received {:raw_request, raw}
    refute raw =~ ~s("limit":10)
  end
end
