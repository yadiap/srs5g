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

  @data_pribadi_valid_query """
  query getDataPribadiValid(
    $orderBy: DataPribadiFieldsEnum
    $limit: Int
    $sort: SortByEnum
    $skip: Int
    $search: String
    $tahap: Int
  ) {
    getDataPribadiValid(
      orderBy: $orderBy
      limit: $limit
      sort: $sort
      skip: $skip
      search: $search
      tahap: $tahap
    ) {
      totalPages
      totalItems
      currentPage
      data {
        id
        batch
        namaMahasiswa
        keterangan
        statusValidasiDp {
          keterangan
        }
        dpSementara {
          id
          nac
        }
        nim
        dataPribadiInfoUt {
          upbjj {
            namaUpbjj
          }
          programStudi {
            kodeProgramStudi
            fakultasData {
              namaFakultas
            }
          }
        }
        dataPribadiInfoPokjar {
          pokjarUt {
            namaPokjar
          }
        }
      }
    }
  }
  """

  @search_data_validasi_query """
  query searchDataValidasi(
    $search: String!
    $limit: Int!
    $skip: Int!
    $orderBy: DataPribadiSementaraFieldsEnum
    $sort: SortByEnum
    $tahap: Int
    $laporan: Boolean
  ) {
    searchDataValidasi(
      search: $search
      limit: $limit
      skip: $skip
      orderBy: $orderBy
      sort: $sort
      tahap: $tahap
      laporan: $laporan
    ) {
      totalPages
      totalItems
      currentPage
      data {
        id
        batch
        nac
        namaMahasiswa
        masaRegistrasiAwal
        idValidator
        updatedAt
        validator {
          id
          name
          group {
            namaGroup
            unit {
              name
            }
          }
        }
        updatedAt
        keterangan
        infoKontak {
          updatedAt
          noHpMahasiswa
          alamatEmailMahasiswa
        }
        manajemenBerkasHeader {
          updatedAt
        }
        billingHeader {
          idStatusTerbayar
          idStatusBilling
          statusTerbayar {
            id
            keterangan
          }
        }
        dataPribadi {
          createdAt
          updatedAt
          nim
          statusValidasiDp {
            keterangan
          }
          tVervalMhs {
            id
            idMhs
            idValidator
            updatedAt
            user {
              id
              name
              group {
                namaGroup
                unit {
                  name
                }
              }
            }
            statusValidasiDp {
              id
              kodeStatusValidasi
              keterangan
            }
          }
        }
        statusValidasiDp {
          keterangan
        }
        tSkorMhs {
          idMhs: id_mhs
          nilai
          kodeSkor
        }
        dpSementaraInfoUt {
          updatedAt
          idCmhs
          upbjj {
            namaUpbjj
          }
          sipas {
            namaSipas
          }
          programStudi {
            updatedAt
            kodeProgramStudi
            komponenSkor
            fakultasData {
              updatedAt
              id
              namaFakultas
              kodeFakultas
            }
          }
        }
        dpSementaraInfoPokjar {
          updatedAt
          pokjarUt {
            namaPokjar
          }
        }
      }
    }
  }
  """

  @log_gagal_entry_yudisium_query """
  query GetLogGagalEntryYudisium($payload: ArgEnrtyYudisum) {
    getLogGagalEntryYudisium(payload: $payload) {
      id
      batch_id
      masa
      tahap
      jumlah_data
      jumlah_berhasil
      jumlah_gagal
      details {
        nim
        nama_mahasiswa
        status
        message
      }
      created_at
      updated_at
    }
  }
  """

  @data_entry_yudisium_query """
  query getDataEntryYudisium($masa: String!, $kodeProdi: String!, $tahap: Int) {
    getDataEntryYudisium(
      payload: { masa: $masa, kodeProdi: $kodeProdi, tahap: $tahap }
    ) {
      nim
      nama_mahasiswa
      status_validasi
      masa
      keterangan
      tahap_yudisium
    }
  }
  """

  @check_data_penjaringan_1on1_query """
  query {
    CheckDataPenjaringan1on1(nim: __NIM__, masa: __MASA__) {
      nim
      nama_mahasiswa
      tempat_lahir_mahasiswa
      tanggal_lahir_mahasiswa
      nama_upbjj
      kode_upbjj
      keterangan
      id_program_studi
      kode_program_studi
      nama_program_studi
      kode_pendidikan_akhir
      nama_pendidikan_akhir
      kode_jurusan_asal
      nama_jurusan_asal
      masa_registrasi_awal
      sks_dp
      ipk_dp
    }
  }
  """

  @data_drop_mata_kuliah_query """
  query {
    getDataDropMataKuliah(nim: __NIM__) {
      dataMataKuliah {
        id
        idMhs
        idMasa
        idMatakuliah
        masa
        namaMatakuliah
        kodeMatakuliah
        grade
      }
      dataMataKuliahDrop {
        id
        idMhs
        idMasa
        idMatakuliah
        masa
        namaMatakuliah
        kodeMatakuliah
        grade
      }
    }
  }
  """

  @info_entry_yudisium_query """
  query GetInfoEntryYudisium($payload: InfoEntryYudisiumArgs!) {
    getInfoEntryYudisium(payload: $payload) {
      nim
      namaMahasiswa
      kodeProgramStudi
      namaProgramStudi
      sksYudisium
      ipkDp
      petugas
      tanggalProses
    }
  }
  """

  @update_ipk_1_1_query """
  mutation updateIpk1_1($nim: String!) {
    updateIPK1_1(nim: $nim) {
      message
    }
  }
  """

  @peragaan_dp_by_params_query """
  query getPeragaanDpByParams($nim: String) {
    getPeragaanDpByParams(payload: { nim: $nim }) {
      createdBy
      createdAt
      id
      idCmhs
      nim
      nac
      namaMahasiswa
      batch

      kodeStatusDp
      keteranganStatusDp

      idUpbjj
      kodeUpbjj
      namaUpbjj

      kodeJenjang
      namaJenjang

      isPendidikanTerakhirSlta
      namaSekolahAsal
      alamatSekolahAsal

      namaFakultas
      kodeFakultas

      namaProgramStudi
      kodeProgramStudi

      namaSipas
      kodeSipas

      nik
      tempatLahirMhs
      tanggalLahirMhs
      namaAgama
      jenisKelamin
      kewarganegaraan
      namaIbuKandung
      statusKawin

      masaRegistrasiAwal
      keteranganMasaRegistrasiAwal

      alamatMahasiswa
      namaProvinsi
      namaKabko
      kodePos
      namaPos
      namaKecamatan
      nomorHpMahasiswa
      nomorTeleponMhs
      nomorTeleponMhs2
      nomorTeleponKantor
      nomorKontakKerabat
      alamatEmailMhs
      alamatEmailAlternatif
      idProgressAdmisi
      keteranganProgressAdmisi
      akunFb
      akunIg
      akunTwitter
      namaPendidikanAkhir
      pernahKuliah
      nomorIjazah
      tahunIjazah
      namaJurusanAsal
      ipkDp
      ipkAsal
      statusPengajuanAlihKredit
      nirmAsal
      perguruanTinggiAsal
      statusKerja
      sumberInformasi
      tujuanMasuk
      lamaStudi
      keteranganLamaStudi
      namaBank
      nomorRekening
      namaPemilikRekening
      menggunakanAlatBantu
      namaKategoriDisabilitas
      keteranganDisabilitas
      namaTingkatMengajar
      bidangStudiGuru
      bidangStudiDiajarkan
      nomorNuptk
      namaLamaAjar
      tempatMengajar
      statusGuru
      idPokjar
      namaPokjar
      alamatPokjar
      emailPokjar
      nomorHpPokjar

      validatorVervalSatu {
        namaValidator
        upbjjValidator
        unitValidator
        tanggalValidasi
      }
      validatorVervalDua {
        namaValidator
        upbjjValidator
        unitValidator
      }
    }
  }
  """

  @all_bill_mhs_query """
  query {
    getAllBillMhs(payload: { nim: __NIM__ }) {
      data {
        idmasa
        masa
        ketmasa
        nobilling
        idjenisbayar
        keteranganjenisbayar
        totalbayar
        idstatusbilling
        keteranganstatusbilling
        idstatusbayar
        keteranganstatusbayar
        tanggallunas
        countdownstart
        countdownfinish
      }
      tagihanSaatIni
      totalTagihanLunas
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
      Client.new(Keyword.take(opts, [:base_url, :kelulusan_url, :sia_url, :req_options]))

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
  def laporan_ajuan_sanggah(client, is_proccess) when is_boolean(is_proccess) do
    query = String.replace(@laporan_ajuan_sanggah_query, "IS_PROCCESS", to_string(is_proccess))
    Client.graphql(client, query)
  end

  @spec ajuan_sanggah(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def ajuan_sanggah(client), do: Client.graphql(client, @ajuan_sanggah_query)

  @data_pribadi_valid_defaults %{
    "limit" => 10,
    "skip" => 0,
    "search" => "",
    "sort" => nil,
    "tahap" => 1
  }

  @spec data_pribadi_valid(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def data_pribadi_valid(client, params \\ %{}) do
    Client.graphql(
      client,
      @data_pribadi_valid_query,
      Map.merge(@data_pribadi_valid_defaults, stringify_keys(params))
    )
  end

  @search_data_validasi_defaults %{
    "search" => "",
    "limit" => 10,
    "skip" => 0,
    "sort" => nil,
    "tahap" => 1,
    "laporan" => true
  }

  @spec search_data_validasi(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def search_data_validasi(client, params \\ %{}) do
    Client.graphql(
      client,
      @search_data_validasi_query,
      Map.merge(@search_data_validasi_defaults, stringify_keys(params))
    )
  end

  @spec log_gagal_entry_yudisium(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def log_gagal_entry_yudisium(client, payload) do
    Client.graphql(
      client,
      @log_gagal_entry_yudisium_query,
      %{"payload" => payload},
      endpoint: :kelulusan
    )
  end

  @spec data_entry_yudisium(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def data_entry_yudisium(client, params) do
    Client.graphql(client, @data_entry_yudisium_query, params, endpoint: :kelulusan)
  end

  @spec check_data_penjaringan_1on1(Client.t(), String.t(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def check_data_penjaringan_1on1(client, nim, masa) do
    query =
      @check_data_penjaringan_1on1_query
      |> String.replace("__NIM__", Jason.encode!(nim))
      |> String.replace("__MASA__", Jason.encode!(masa))

    Client.graphql(client, query, %{}, endpoint: :kelulusan)
  end

  @spec data_drop_mata_kuliah(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def data_drop_mata_kuliah(client, nim) do
    query = String.replace(@data_drop_mata_kuliah_query, "__NIM__", Jason.encode!(nim))
    Client.graphql(client, query, %{}, endpoint: :kelulusan)
  end

  @spec info_entry_yudisium(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def info_entry_yudisium(client, payload) do
    Client.graphql(
      client,
      @info_entry_yudisium_query,
      %{"payload" => payload},
      endpoint: :kelulusan
    )
  end

  @doc """
  Recomputes the student's IPK on the server.

  This mutation writes data. It is never called by this library on its own.
  """
  @spec update_ipk_1_1(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def update_ipk_1_1(client, nim) do
    Client.graphql(client, @update_ipk_1_1_query, %{"nim" => nim}, endpoint: :kelulusan)
  end

  @spec peragaan_dp_by_params(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def peragaan_dp_by_params(client, nim) do
    Client.graphql(client, @peragaan_dp_by_params_query, %{"nim" => nim})
  end

  @spec all_bill_mhs(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def all_bill_mhs(client, nim) do
    query = String.replace(@all_bill_mhs_query, "__NIM__", Jason.encode!(nim))
    Client.graphql(client, query, %{})
  end

  defp stringify_keys(map), do: Map.new(map, fn {key, value} -> {to_string(key), value} end)
end
