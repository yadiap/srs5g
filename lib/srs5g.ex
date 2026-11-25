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

  @upbjj_query """
  query {
    getAllUpbjjForFilter {
      id
      kodeUpbjj
      namaUpbjj
    }
  }
  """

  @program_studi_query """
  query {
    getAllProgramStudiForFilter {
      id
      kodeProgramStudi
      namaProgramStudi
    }
  }
  """

  @waktu_validasi_query """
  query getWaktuValidasi {
    getWaktuValidasi {
      tanggalSekarang
      masaValidasi
      jadwalBukaValidasi
      jadwalTutupValidasi
      jadwalBukaRegistrasiMtk
      jadwalTutupRegistrasiMtk
    }
  }
  """

  @waktu_validasi_sanggah_rpl_query """
  query getWaktuValidasiSanggahRPL {
    getWaktuValidasiSanggahRPL {
      tanggalSekarang
      masaValidasi
      jadwalBukaValidasi
      jadwalTutupValidasi
      jadwalBukaRegistrasiMtk
      jadwalTutupRegistrasiMtk
    }
  }
  """

  @laporan_ajuan_sanggah_query """
  query Query {
    getLaporanAjuanSanggah(isProccess: IS_PROCCESS) {
      nama_mahasiswa
      nim
      nama_fakultas
      kode_program_studi
      nama_program_studi
      keterangan
      tanggal_ajuan
    }
  }
  """

  @ajuan_sanggah_query """
  query AjuanSanggah {
    ajuanSanggah {
      id_mhs
      nama_mhs
      nim
      id_fakultas
      kode_fakultas
      nama_fakultas
      id_program_studi
      nama_program_studi
      kode_program_studi
      keterangan
      validator_terakhir
      terdaftar_pada_tanggal
    }
  }
  """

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

  @spec upbjj(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def upbjj(client), do: Client.graphql(client, @upbjj_query)

  @spec program_studi(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def program_studi(client), do: Client.graphql(client, @program_studi_query)

  @spec waktu_validasi(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def waktu_validasi(client), do: Client.graphql(client, @waktu_validasi_query)

  @spec waktu_validasi_sanggah_rpl(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def waktu_validasi_sanggah_rpl(client),
    do: Client.graphql(client, @waktu_validasi_sanggah_rpl_query)

  @spec laporan_ajuan_sanggah(Client.t(), boolean()) :: {:ok, map()} | {:error, Error.t()}
  def laporan_ajuan_sanggah(client, is_proccess) do
    query = String.replace(@laporan_ajuan_sanggah_query, "IS_PROCCESS", to_string(is_proccess))
    Client.graphql(client, query)
  end

  @spec ajuan_sanggah(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def ajuan_sanggah(client), do: Client.graphql(client, @ajuan_sanggah_query)
end