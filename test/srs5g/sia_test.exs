defmodule Srs5g.SiaTest do
  use ExUnit.Case, async: true
  use Srs5g.HTTPCase

  setup do
    bypass = Bypass.open()
    {:ok, bypass: bypass, client: client(bypass, token: "token")}
  end

  test "transkrip_sementara/3 gets PDF with query params", %{bypass: bypass, client: client} do
    Bypass.expect(bypass, "GET", "/sia/api/internal/cetak-transkip-sementara", fn conn ->
      assert conn.query_string == "nim=000000000&type=rpl"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer token"]
      Plug.Conn.resp(conn, 200, "%PDF")
    end)

    assert {:ok, "%PDF"} = Srs5g.Sia.transkrip_sementara(client, "000000000", "rpl")
  end

  test "get_berkas/3 builds path from ids", %{bypass: bypass, client: client} do
    Bypass.expect(bypass, "GET", "/sia/api/internal/get-berkas-admisi/transkrip/123/8", fn conn ->
      Plug.Conn.resp(conn, 200, "pdf-body")
    end)

    assert {:ok, "pdf-body"} = Srs5g.Sia.get_berkas(client, "123", "8")
  end

  test "returns error on non-2xx", %{bypass: bypass, client: client} do
    Bypass.expect(bypass, "GET", "/sia/api/internal/cetak-transkip-sementara", fn conn ->
      Plug.Conn.resp(conn, 404, "not found")
    end)

    assert {:error, %Srs5g.Error{status: 404}} =
             Srs5g.Sia.transkrip_sementara(client, "000000000")
  end

  test "rejects ids that are not simple path segments", %{client: client} do
    assert {:error, %Srs5g.Error{}} = Srs5g.Sia.get_berkas(client, "../admin", "8")
  end

  test "rejects a bad second id", %{client: client} do
    assert {:error, %Srs5g.Error{}} = Srs5g.Sia.get_berkas(client, "123", "../8")
  end

  test "rejects a decoded JSON body on a download", %{bypass: bypass, client: client} do
    Bypass.expect(bypass, "GET", "/sia/api/internal/cetak-transkip-sementara", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, Jason.encode!(%{"error" => "sso required"}))
    end)

    assert {:error, %Srs5g.Error{message: "unexpected download response"}} =
             Srs5g.Sia.transkrip_sementara(client, "000000000")
  end
end
