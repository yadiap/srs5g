defmodule Srs5g.ExtraQueriesTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, client: client(bypass, token: "token")}
  end

  test "peragaan_dp_by_params/2 sends nim variable", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getPeragaanDpByParams" => %{"nim" => "000000000"}}})

    assert {:ok, %{"getPeragaanDpByParams" => %{"nim" => "000000000"}}} =
             Srs5g.peragaan_dp_by_params(client, "000000000")

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "query getPeragaanDpByParams($nim: String)"
    assert query =~ "validatorVervalDua"
    assert variables == %{"nim" => "000000000"}
  end

  test "all_bill_mhs/2 inlines nim", %{bypass: bypass, client: client} do
    respond(bypass, %{"data" => %{"getAllBillMhs" => %{"tagihanSaatIni" => 0}}})

    assert {:ok, %{"getAllBillMhs" => %{"tagihanSaatIni" => 0}}} =
             Srs5g.all_bill_mhs(client, "000000000")

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ ~s|getAllBillMhs(payload: { nim: "000000000" })|
    assert query =~ "tagihanSaatIni"
    assert variables == %{}
  end
end
