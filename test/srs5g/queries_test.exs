defmodule Srs5g.QueriesTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, client: client(bypass, token: "token")}
  end

  test "upbjj/1 selects filter fields", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getAllUpbjjForFilter" => [%{"id" => 1}]}})

    assert {:ok, %{"getAllUpbjjForFilter" => [%{"id" => 1}]}} = Srs5g.upbjj(client)
    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "getAllUpbjjForFilter"
    assert query =~ "kodeUpbjj"
    assert variables == %{}
  end

  test "program_studi/1 selects filter fields", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getAllProgramStudiForFilter" => []}})

    assert {:ok, %{"getAllProgramStudiForFilter" => []}} = Srs5g.program_studi(client)
    assert_received {:request, %{"query" => query}, _headers}
    assert query =~ "getAllProgramStudiForFilter"
    assert query =~ "kodeProgramStudi"
  end

  test "waktu_validasi/1 selects schedule fields", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getWaktuValidasi" => %{}}})

    assert {:ok, %{"getWaktuValidasi" => %{}}} = Srs5g.waktu_validasi(client)
    assert_received {:request, %{"query" => query}, _headers}
    assert query =~ "getWaktuValidasi"
    assert query =~ "jadwalTutupRegistrasiMtk"
  end

  test "waktu_validasi_sanggah_rpl/1 selects schedule fields", %{
    bypass: bypass,
    client: client
  } do
    respond(bypass, %{"data" => %{"getWaktuValidasiSanggahRPL" => %{}}})

    assert {:ok, %{"getWaktuValidasiSanggahRPL" => %{}}} =
             Srs5g.waktu_validasi_sanggah_rpl(client)

    assert_received {:request, %{"query" => query}, _headers}
    assert query =~ "getWaktuValidasiSanggahRPL"
  end

  test "laporan_ajuan_sanggah/2 interpolates the boolean", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getLaporanAjuanSanggah" => []}})

    assert {:ok, %{"getLaporanAjuanSanggah" => []}} =
             Srs5g.laporan_ajuan_sanggah(client, true)

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "getLaporanAjuanSanggah(isProccess: true)"
    assert variables == %{}
  end

  test "laporan_ajuan_sanggah/2 sends false when asked", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getLaporanAjuanSanggah" => []}})

    assert {:ok, _} = Srs5g.laporan_ajuan_sanggah(client, false)
    assert_received {:request, %{"query" => query}, _headers}
    assert query =~ "getLaporanAjuanSanggah(isProccess: false)"
  end

  test "laporan_ajuan_sanggah/2 rejects non-boolean input", %{client: client} do
    assert_raise FunctionClauseError, fn ->
      apply(Srs5g, :laporan_ajuan_sanggah, [client, "true"])
    end
  end

  test "ajuan_sanggah/1 selects sanggah fields", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"ajuanSanggah" => []}})

    assert {:ok, %{"ajuanSanggah" => []}} = Srs5g.ajuan_sanggah(client)
    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query AjuanSanggah"
    assert query =~ "terdaftar_pada_tanggal"
    assert variables == %{}
  end
end
