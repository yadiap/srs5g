defmodule Srs5g.KelulusanMutationTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  test "update_ipk_1_1/2 sends nim and returns message" do
    bypass = Bypass.open()
    client = client(bypass, token: "token")

    respond(
      bypass,
      %{"data" => %{"updateIPK1_1" => %{"message" => "ok"}}},
      200,
      "/kelulusan/api/graphql"
    )

    assert {:ok, %{"updateIPK1_1" => %{"message" => "ok"}}} =
             Srs5g.update_ipk_1_1(client, "000000000")

    assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
    assert query =~ "mutation updateIpk1_1($nim: String!)"
    assert query =~ "updateIPK1_1(nim: $nim)"
    assert variables == %{"nim" => "000000000"}
  end
end
