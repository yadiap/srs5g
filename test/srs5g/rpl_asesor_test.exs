defmodule Srs5g.RplAsesorTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass}
  end

  # Every asesor query: name, the call, the variables it must send, and a
  # fragment of the document that proves the right field is asked for.
  defp cases(client) do
    [
      {"data_assesment_rpl", fn -> Srs5g.data_assesment_rpl(client) end, %{},
       "getDataAssesmentRpl"},
      {"data_assesment_perolehan", fn -> Srs5g.data_assesment_perolehan(client) end, %{},
       "getDataAssesmentPerolehan"},
      {"data_mtk_assesment_transfer",
       fn -> Srs5g.data_mtk_assesment_transfer(client, 200_136) end, %{"idMhs" => 200_136},
       "getDataMtkAssesmentTransfer"},
      {"data_mtk_formulir", fn -> Srs5g.data_mtk_formulir(client, 200_136, true) end,
       %{"idMhs" => 200_136, "forceValidation" => true}, "getDataMtkFormulir"},
      {"existing_match_results", fn -> Srs5g.existing_match_results(client, 200_136) end,
       %{"idMhs" => 200_136}, "getExistingMatchResults"},
      {"detail_evaluasi", fn -> Srs5g.detail_evaluasi(client, 200_136, 12) end,
       %{"idMhs" => 200_136, "idMatakuliah" => 12}, "detailEvaluasi"},
      {"detail_mtk_ut_asal", fn -> Srs5g.detail_mtk_ut_asal(client, 200_136, 12) end,
       %{"idMhs" => 200_136, "idMatakuliah" => 12}, "detailMtkUtAsal"},
      {"cek_status_assesment", fn -> Srs5g.cek_status_assesment(client, 200_136) end,
       %{"idMhs" => 200_136}, "cekStatusAssesment"},
      {"list_berkas_perolehan", fn -> Srs5g.list_berkas_perolehan(client, 200_136, 12) end,
       %{"idMhs" => 200_136, "idMatakuliah" => 12}, "listBerkasPerolehan"},
      {"search_mtk_transfer", fn -> Srs5g.search_mtk_transfer(client, 200_136, "manajemen") end,
       %{"idMhs" => 200_136, "param" => "manajemen"}, "searchMtkTransfer"},
      {"data_grade_ak_transfer", fn -> Srs5g.data_grade_ak_transfer(client) end, %{},
       "dataGradeAkTransfer"},
      {"peragaan_alih_kredit_by_nim",
       fn -> Srs5g.peragaan_alih_kredit_by_nim(client, "043000001") end, %{"nim" => "043000001"},
       "getPeragaanAlihKreditByNim"},
      {"peragaan_alih_kredit_by_nim_detail",
       fn ->
         Srs5g.peragaan_alih_kredit_by_nim_detail(client, "043000001", "2024-01-31T00:00:00.000Z")
       end, %{"nim" => "043000001", "tanggal_sk" => "2024-01-31T00:00:00.000Z"},
       "getPeragaanAlihKreditByNimDetail"},
      {"peragaan_alih_kredit_ajuan_mtk_rpl_by_nim",
       fn -> Srs5g.peragaan_alih_kredit_ajuan_mtk_rpl_by_nim(client, "043000001") end,
       %{"nim" => "043000001"}, "getPeragaanAlihKreditAjuanMtkRplByNim"},
      {"detail_ajuan_sanggah", fn -> Srs5g.detail_ajuan_sanggah(client, 200_136) end,
       %{"idMhs" => 200_136}, "detailAjuanSanggah"},
      {"matakuliah_ajuan_sanggah_dibebaskan",
       fn -> Srs5g.matakuliah_ajuan_sanggah_dibebaskan(client, 200_136) end,
       %{"idMhs" => 200_136}, "matakuliahAjuanSanggahDibebaskan"}
    ]
  end

  test "every asesor query sends its variables to the main endpoint", %{bypass: bypass} do
    respond(bypass, %{"data" => %{"ok" => true}})
    client = client(bypass)

    for {name, call, expected_vars, field} <- cases(client) do
      assert {:ok, _} = call.(), "#{name} failed"
      assert_received {:request, %{"query" => query, "variables" => variables}, []}
      assert variables == expected_vars, "#{name} sent #{inspect(variables)}"
      assert query =~ field, "#{name} did not ask for #{field}"
    end
  end

  test "sanggah detail asks for both course lists in one request", %{bypass: bypass} do
    respond(bypass, %{"data" => %{"matakuliahAjuanSanggahDibebaskan" => []}})

    assert {:ok, _} = Srs5g.matakuliah_ajuan_sanggah_dibebaskan(client(bypass), 200_136)

    assert_received {:request, %{"query" => query}, []}
    assert query =~ "matakuliahAjuanSanggahDibebaskan"
    assert query =~ "matakuliahAjuanSanggahDitolak"
  end
end
