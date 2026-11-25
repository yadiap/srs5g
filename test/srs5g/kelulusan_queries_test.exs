defmodule Srs5g.KelulusanQueriesTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  @path "/kelulusan/api/graphql"

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, client: client(bypass, token: "token")}
  end

  test "log_gagal_entry_yudisium/2 posts payload", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getLogGagalEntryYudisium" => []}}, 200, @path)

    payload = %{"kodeProdi" => "51", "masa" => "20261", "tahap" => nil}

    assert {:ok, %{"getLogGagalEntryYudisium" => []}} =
             Srs5g.log_gagal_entry_yudisium(client, payload)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query GetLogGagalEntryYudisium($payload: ArgEnrtyYudisum)"
    assert variables == %{"payload" => payload}
  end

  test "data_entry_yudisium/2 sends flat variables", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getDataEntryYudisium" => []}}, 200, @path)

    params = %{"kodeProdi" => "51", "masa" => "20261", "tahap" => nil}
    assert {:ok, %{"getDataEntryYudisium" => []}} = Srs5g.data_entry_yudisium(client, params)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query getDataEntryYudisium"
    assert variables == params
  end

  test "check_data_penjaringan_1on1/3 inlines nim and masa", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"CheckDataPenjaringan1on1" => %{}}}, 200, @path)

    assert {:ok, %{"CheckDataPenjaringan1on1" => %{}}} =
             Srs5g.check_data_penjaringan_1on1(client, "000000000", "20261")

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}

    assert query =~ ~s|CheckDataPenjaringan1on1(nim: "000000000", masa: "20261")|
    assert query =~ "sks_dp"
    assert variables == %{}
  end

  test "data_drop_mata_kuliah/2 inlines nim", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getDataDropMataKuliah" => %{}}}, 200, @path)

    assert {:ok, %{"getDataDropMataKuliah" => %{}}} =
             Srs5g.data_drop_mata_kuliah(client, "000000000")

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ ~s|getDataDropMataKuliah(nim: "000000000")|
    assert query =~ "dataMataKuliahDrop"
    assert variables == %{}
  end

  test "info_entry_yudisium/2 posts payload", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getInfoEntryYudisium" => []}}, 200, @path)

    payload = %{"kodeProgramStudi" => "72", "masa" => "20261"}
    assert {:ok, %{"getInfoEntryYudisium" => []}} = Srs5g.info_entry_yudisium(client, payload)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query GetInfoEntryYudisium($payload: InfoEntryYudisiumArgs!)"
    assert variables == %{"payload" => payload}
  end
end
