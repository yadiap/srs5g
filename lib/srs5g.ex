defmodule Srs5g do
  @moduledoc """
  Client for the SRS5G GraphQL API.

  Log in first, then pass the returned client to the query functions:

      {:ok, client} = Srs5g.login(email, password)
      {:ok, page} = Srs5g.search_data_validasi(client, %{"tahap" => 1})

  Responses are raw decoded maps with string keys. The API mixes camelCase and
  snake_case field names; this library does not rename them.

  ## RPL asesor

  The functions from `data_assesment_rpl/1` to
  `matakuliah_ajuan_sanggah_dibebaskan/2` are the queries the web app shows to
  the `ASESOR_FAKULTAS` role (FHISIP asesor). Another role gets a 401 or an
  empty result from them.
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

  `email` and `password` are sent as the `$user` variable. `opts` accepts
  `:base_url`, `:kelulusan_url`, `:sia_url`, and `:req_options`, like
  `Srs5g.Client.new/1`.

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

  @login_sso_query "mutation { loginSso }"

  @doc """
  Logs in with Microsoft SSO and returns a client carrying the SRS bearer token.

  Runs the device code flow from `Srs5g.Sso`, then sends the Microsoft access
  token to `loginSso` as `Authorization: Bearer`. The returned token is the SRS
  session token, the same one `login/3` returns.

  The user must open a browser and enter the code. By default the prompt is
  printed with `IO.puts/1`. Pass `:on_prompt`, a `fun/1` that receives the
  device response map, to show it another way.

  `opts` also accepts the `Srs5g.Sso` options (`:client_id`, `:scope`,
  `:authority`, `:device_code_url`, `:token_url`, `:sleep`, `:req_options`) and
  the `Srs5g.Client.new/1` options (`:base_url`, `:kelulusan_url`, `:sia_url`).

  There is no refresh mutation. Call this again when a request returns 401.
  """
  @spec login_sso(keyword()) :: {:ok, Client.t()} | {:error, Error.t()}
  def login_sso(opts \\ []) do
    with {:ok, device} <- Srs5g.Sso.start_device_flow(opts),
         :ok <- prompt(device, opts),
         {:ok, %{"access_token" => microsoft_token}} <- Srs5g.Sso.wait_for_token(device, opts),
         client =
           Client.new(Keyword.take(opts, [:base_url, :kelulusan_url, :sia_url, :req_options])),
         {:ok, %{"loginSso" => token}} when is_binary(token) <-
           Client.graphql(%{client | token: microsoft_token}, @login_sso_query) do
      {:ok, %{client | token: token}}
    else
      {:ok, _response} -> {:error, Error.new("unexpected loginSso response")}
      {:error, error} -> {:error, error}
    end
  end

  defp prompt(device, opts) do
    case Keyword.get(opts, :on_prompt) do
      fun when is_function(fun, 1) ->
        fun.(device)
        :ok

      _other ->
        IO.puts("Buka #{device["verification_uri"]} lalu masukkan kode #{device["user_code"]}.")
    end
  end

  @doc """
  Fetches the UPBJJ list used by filters (`getAllUpbjjForFilter`).

  Takes no variables. Returns `{:ok, %{"getAllUpbjjForFilter" => list}}`.
  """
  @spec upbjj(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def upbjj(client), do: Client.graphql(client, @upbjj_query)

  @doc """
  Fetches the program studi list used by filters (`getAllProgramStudiForFilter`).

  Takes no variables. Returns `{:ok, %{"getAllProgramStudiForFilter" => list}}`.
  """
  @spec program_studi(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def program_studi(client), do: Client.graphql(client, @program_studi_query)

  @doc """
  Fetches the current validation schedule (`getWaktuValidasi`).

  Takes no variables. Returns validation and registration window fields.
  """
  @spec waktu_validasi(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def waktu_validasi(client), do: Client.graphql(client, @waktu_validasi_query)

  @doc """
  Fetches the RPL sanggah validation schedule (`getWaktuValidasiSanggahRPL`).

  Takes no variables. Returns the same window fields as `waktu_validasi/1`.
  """
  @spec waktu_validasi_sanggah_rpl(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def waktu_validasi_sanggah_rpl(client),
    do: Client.graphql(client, @waktu_validasi_sanggah_rpl_query)

  @doc """
  Fetches the sanggah report (`getLaporanAjuanSanggah`).

  `is_proccess` must be a boolean and is sent inline as `isProccess`.
  Takes no other variables.
  """
  @spec laporan_ajuan_sanggah(Client.t(), boolean()) :: {:ok, map()} | {:error, Error.t()}
  def laporan_ajuan_sanggah(client, is_proccess) when is_boolean(is_proccess) do
    query = String.replace(@laporan_ajuan_sanggah_query, "IS_PROCCESS", to_string(is_proccess))
    Client.graphql(client, query)
  end

  @doc """
  Fetches all sanggah submissions (`ajuanSanggah`).

  Takes no variables. Returns `{:ok, %{"ajuanSanggah" => list}}`.
  """
  @spec ajuan_sanggah(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def ajuan_sanggah(client), do: Client.graphql(client, @ajuan_sanggah_query)

  @data_pribadi_valid_defaults %{
    "limit" => 10,
    "skip" => 0,
    "search" => "",
    "sort" => nil,
    "tahap" => 1
  }

  @doc """
  Fetches validated personal data (`getDataPribadiValid`).

  `params` accepts `orderBy`, `limit`, `skip`, `search`, `sort`, and `tahap`.
  Defaults:

      %{"limit" => 10, "skip" => 0, "search" => "", "sort" => nil, "tahap" => 1}

  `orderBy` is omitted unless passed. `limit`, `skip`, and `tahap` are integers;
  `orderBy` and `sort` are API enum strings. Extra keys are forwarded.
  """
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

  @doc """
  Searches validation rows (`searchDataValidasi`).

  `params` accepts `search`, `limit`, `skip`, `orderBy`, `sort`, `tahap`, and
  `laporan`. Defaults:

      %{
        "search" => "",
        "limit" => 10,
        "skip" => 0,
        "sort" => nil,
        "tahap" => 1,
        "laporan" => true
      }

  `search`, `limit`, and `skip` are required by GraphQL and are always filled.
  `laporan: true` allows checking tahap 1 and 2. `orderBy` is omitted unless
  passed. Pagination is offset based.
  """
  @spec search_data_validasi(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def search_data_validasi(client, params \\ %{}) do
    Client.graphql(
      client,
      @search_data_validasi_query,
      Map.merge(@search_data_validasi_defaults, stringify_keys(params))
    )
  end

  @doc """
  Fetches failed yudisium entry logs (`getLogGagalEntryYudisium`).

  `payload` accepts `kodeProdi` (string), `masa` (string), and `tahap`
  (integer or nil). It is sent as `%{"payload" => payload}` to the kelulusan
  endpoint. The API type name is spelled `ArgEnrtyYudisum`; keep it as is.
  """
  @spec log_gagal_entry_yudisium(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def log_gagal_entry_yudisium(client, payload) do
    Client.graphql(
      client,
      @log_gagal_entry_yudisium_query,
      %{"payload" => payload},
      endpoint: :kelulusan
    )
  end

  @doc """
  Fetches yudisium entry rows (`getDataEntryYudisium`).

  `params` is sent flat, not wrapped in `payload`. Required GraphQL variables:
  `masa` (string) and `kodeProdi` (string). Optional: `tahap` (integer or nil).
  """
  @spec data_entry_yudisium(Client.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def data_entry_yudisium(client, params) do
    Client.graphql(client, @data_entry_yudisium_query, params, endpoint: :kelulusan)
  end

  @doc """
  Checks one student for yudisium data (`CheckDataPenjaringan1on1`).

  `nim` and `masa` are strings sent inline in the query, escaped with
  `Jason.encode!/1`. Takes no variables.
  """
  @spec check_data_penjaringan_1on1(Client.t(), String.t(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def check_data_penjaringan_1on1(client, nim, masa) do
    query =
      @check_data_penjaringan_1on1_query
      |> String.replace("__NIM__", Jason.encode!(nim))
      |> String.replace("__MASA__", Jason.encode!(masa))

    Client.graphql(client, query, %{}, endpoint: :kelulusan)
  end

  @doc """
  Fetches dropped course rows (`getDataDropMataKuliah`).

  `nim` is a string sent inline in the query, escaped with `Jason.encode!/1`.
  Takes no variables.
  """
  @spec data_drop_mata_kuliah(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def data_drop_mata_kuliah(client, nim) do
    query = String.replace(@data_drop_mata_kuliah_query, "__NIM__", Jason.encode!(nim))
    Client.graphql(client, query, %{}, endpoint: :kelulusan)
  end

  @doc """
  Fetches yudisium entry info (`getInfoEntryYudisium`).

  `payload` is sent as `%{"payload" => payload}`. The source sample uses
  `kodeProgramStudi` (string) and `masa` (string).
  """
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
  Recomputes the student's IPK on the server (`updateIPK1_1`).

  `nim` is a required string sent as the `$nim` variable.

  This mutation writes data. It is never called by this library on its own.
  """
  @spec update_ipk_1_1(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def update_ipk_1_1(client, nim) do
    Client.graphql(client, @update_ipk_1_1_query, %{"nim" => nim}, endpoint: :kelulusan)
  end

  @doc """
  Fetches a DP preview by NIM (`getPeragaanDpByParams`).

  `nim` is sent as the nullable `$nim` variable inside
  `payload: { nim: $nim }`. Returns the full DP record with validators.
  """
  @spec peragaan_dp_by_params(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def peragaan_dp_by_params(client, nim) do
    Client.graphql(client, @peragaan_dp_by_params_query, %{"nim" => nim})
  end

  @doc """
  Fetches a student's billing rows (`getAllBillMhs`).

  `nim` is a string sent inline in the query, escaped with `Jason.encode!/1`.
  Takes no variables.
  """
  @spec all_bill_mhs(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def all_bill_mhs(client, nim) do
    query = String.replace(@all_bill_mhs_query, "__NIM__", Jason.encode!(nim))
    Client.graphql(client, query, %{})
  end

  # RPL asesor queries. The web app gates these behind the ASESOR_FAKULTAS
  # role (FHISIP asesor). Field selections are copied from the production
  # bundle; argument types were confirmed against the live schema.

  @data_assesment_rpl_query """
  query getDataAssesmentRpl {
    getDataAssesmentRpl {
      data {
        idMhs
        idProgramStudi
        batch
        kodeProgramStudi
        namaMhs
        alamatPokjar
        namaPokjar
        kodeFakultas
        namaFakultas
        idJenisAk
        nim
        namaProgramStudi
        keteranganStatusValidasi
        namaValidator
        terakhirValidasi
      }
    }
  }
  """

  @data_assesment_perolehan_query """
  query getDataAssesmentPerolehan {
    getDataAssesmentPerolehan {
      data {
        idMhs
        idProgramStudi
        batch
        kodeProgramStudi
        namaMhs
        alamatPokjar
        namaPokjar
        kodeFakultas
        namaFakultas
        idJenisAk
        nim
        namaProgramStudi
        keteranganStatusValidasi
        namaValidator
        terakhirValidasi
        KodePTAsal
        KodePSAsal
      }
    }
  }
  """

  @data_mtk_assesment_transfer_query """
  query getDataMtkAssesmentTransfer($idMhs: Int) {
    getDataMtkAssesmentTransfer(payload: { idMhs: $idMhs }) {
      data {
        idMhs
        idMatakuliah
        nilaiHurufDiakui
        kodeMtkUt
        namaMtkUt
        sksUt
        kodeMatakuliahAsal
        namaMtkAsal
        gradeAsal
        sksMatakuliahAsal
        gradeUt
      }
    }
  }
  """

  @data_mtk_formulir_query """
  query getDataMtkFormulir($idMhs: Int!, $forceValidation: Boolean!) {
    getDataMtkFormulir(payload: { idMhs: $idMhs, forceValidation: $forceValidation }) {
      idPembebasan
      data {
        idMhs
        idMatakuliah
        kodeMatakuliah
        namaMatakuliah
        idHasilAssesment
        ketHasilAssesment
        statusAjuan
      }
    }
  }
  """

  @existing_match_results_query """
  query GetExistingMatchResults($idMhs: Int!) {
    getExistingMatchResults(payload: { idMhs: $idMhs }) {
      data {
        idMtkUt
        utCourseCode
        utCourseName
        utSks
        originalCourseCode
        originalCourseName
        originalSks
        grade
        confidenceScore
        matchReason
      }
      message
    }
  }
  """

  @detail_evaluasi_query """
  query detailEvaluasi($idMhs: Int, $idMatakuliah: Int) {
    detailEvaluasi(payload: { idMhs: $idMhs, idMatakuliah: $idMatakuliah }) {
      dataDp {
        idMhs
        nac
        nim
        namaMhs
        kodeProdi
        namaProdi
      }
      dataCapaian {
        idEvaluasiDiri
        idStatusPredikatMhs
        capaian
        idStatusPredikatAssesor
      }
      dataKeputusan {
        idEvaluasiDiriHeader
        idMatakuliah
        kodeMatakuliah
        namaMatakuliah
        idHasilAssesment
        ketHasilAssesment
        idKeputusanAjuan
        idJenisTes
        sksUt
        ketJenisTes
        link
        grade
        keterangan
      }
    }
  }
  """

  @detail_mtk_ut_asal_query """
  query detailMtkUtAsal($idMhs: Int, $idMatakuliah: Int) {
    detailMtkUtAsal(payload: { idMhs: $idMhs, idMatakuliah: $idMatakuliah }) {
      dataUt {
        idMatakuliah
        sksUt
        namaMtkUt
        kodeMtkUt
        nilaiHurufDiakui
      }
      dataAsal {
        sksMatakuliahAsal
        kodeMatakuliahAsal
        gradeAsal
        namaMtkAsal
      }
    }
  }
  """

  @cek_status_assesment_query """
  query cekStatusAssesment($idMhs: Int) {
    cekStatusAssesment(payload: { idMhs: $idMhs }) {
      data {
        idMhs
        idMatakuliah
        kodeMatakuliah
        namaMatakuliah
        idHasilAssesment
        ketHasilAssesment
        statusAjuan
      }
    }
  }
  """

  @list_berkas_perolehan_query """
  query listBerkasPerolehan($idMhs: Int, $idMatakuliah: Int) {
    listBerkasPerolehan(payload: { idMhs: $idMhs, idMatakuliah: $idMatakuliah }) {
      id
      idMhs
      idCmhs
      kodeJenisArsip
      namaJenisArsip
      namaFile
      formatFile
      statusGuru
      statusUnggah
      statusBerkas
      directory
      keteranganValidasi
      keterangan
      urutan
      idDpsBerkas
      statusWajib
      link
    }
  }
  """

  @search_mtk_transfer_query """
  query searchMtkTransfer($idMhs: Int, $param: String) {
    searchMtkTransfer(payload: { idMhs: $idMhs, param: $param }) {
      data {
        idMatakuliah
        namaMatakuliah
        kodeMatakuliah
        sksUt
      }
    }
  }
  """

  @data_grade_ak_transfer_query """
  query dataGradeAkTransfer {
    dataGradeAkTransfer {
      data {
        grade
        mutu
      }
    }
  }
  """

  @peragaan_alih_kredit_by_nim_query """
  query getPeragaanAlihKreditByNim($nim: String!) {
    getPeragaanAlihKreditByNim(payload: { nim: $nim }) {
      dataPeragaanAlihKreditHeader {
        nim
        nim_asal
        nama_mahasiswa
        nomor_surat_ak
        kode_pendidikan_akhir
        nama_pendidikan_akhir
        kode_jurusan_asal
        nama_jurusan_asal
        kode_jenis_alih_kredit
        nama_jenis_alih_kredit
        tanggal_sk
        tanggal_sk_show
        created_at
      }
    }
  }
  """

  @peragaan_alih_kredit_by_nim_detail_query """
  query getPeragaanAlihKreditByNimDetail($nim: String!, $tanggal_sk: DateTime!) {
    getPeragaanAlihKreditByNimDetail(payload: { nim: $nim, tanggal_sk: $tanggal_sk }) {
      dataPeragaanAlihKreditDetail {
        kode_matakuliah
        nama_matakuliah
        masa
        sks
        grade
        semester
      }
    }
  }
  """

  @peragaan_alih_kredit_ajuan_mtk_rpl_by_nim_query """
  query getPeragaanAlihKreditAjuanMtkRplByNim($nim: String!) {
    getPeragaanAlihKreditAjuanMtkRplByNim(payload: { nim: $nim }) {
      nim
      namaMahasiswa
      kodeProdi
      namaProdi
      jenisAK
      dataAjuanMrkRpl {
        kodeMtk
        namaMtk
      }
    }
  }
  """

  @detail_ajuan_sanggah_query """
  query DetailAjuanSanggah($idMhs: Int!) {
    detailAjuanSanggah(idMhs: $idMhs) {
      id_mhs
      nim
      nama_mahasiswa
      terdaftar_pada
      keterangan
      status_sanggah
      id_status_pengajuan_sanggah
      alasan_pengajuan_sanggah
    }
  }
  """

  @matakuliah_ajuan_sanggah_dibebaskan_query """
  query MatakuliahAjuanSanggahDibebaskan($idMhs: Int!) {
    matakuliahAjuanSanggahDibebaskan(idMhs: $idMhs) {
      kode_matakuliah
      nama_matakuliah
      sks
      grade
    }
    matakuliahAjuanSanggahDitolak(idMhs: $idMhs) {
      kode_matakuliah
      nama_matakuliah
      sks
      keterangan
    }
  }
  """

  @doc """
  Fetches RPL assessment rows (`getDataAssesmentRpl`).

  Takes no variables. Returns `{:ok, %{"getDataAssesmentRpl" => %{"data" => list}}}`.
  """
  @spec data_assesment_rpl(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def data_assesment_rpl(client),
    do: Client.graphql(client, @data_assesment_rpl_query)

  @doc """
  Fetches RPL recognition rows (`getDataAssesmentPerolehan`).

  Takes no variables. Adds the origin campus fields `KodePTAsal` and
  `KodePSAsal`, which `data_assesment_rpl/1` does not return.
  """
  @spec data_assesment_perolehan(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def data_assesment_perolehan(client),
    do: Client.graphql(client, @data_assesment_perolehan_query)

  @doc """
  Fetches the transfer courses of one RPL applicant
  (`getDataMtkAssesmentTransfer`).

  `id_mhs` is the integer student id, sent inside `payload`.
  """
  @spec data_mtk_assesment_transfer(Client.t(), integer()) ::
          {:ok, map()} | {:error, Error.t()}
  def data_mtk_assesment_transfer(client, id_mhs) do
    Client.graphql(client, @data_mtk_assesment_transfer_query, %{"idMhs" => id_mhs})
  end

  @doc """
  Fetches the assessment form courses of one student (`getDataMtkFormulir`).

  `id_mhs` is an integer and `force_validation` a boolean; both are required.
  """
  @spec data_mtk_formulir(Client.t(), integer(), boolean()) ::
          {:ok, map()} | {:error, Error.t()}
  def data_mtk_formulir(client, id_mhs, force_validation) do
    Client.graphql(client, @data_mtk_formulir_query, %{
      "idMhs" => id_mhs,
      "forceValidation" => force_validation
    })
  end

  @doc """
  Fetches stored course-match results (`getExistingMatchResults`).

  `id_mhs` is a required integer. Each row carries `confidenceScore` and
  `matchReason` from the matching engine.
  """
  @spec existing_match_results(Client.t(), integer()) :: {:ok, map()} | {:error, Error.t()}
  def existing_match_results(client, id_mhs) do
    Client.graphql(client, @existing_match_results_query, %{"idMhs" => id_mhs})
  end

  @doc """
  Fetches one RPL evaluation (`detailEvaluasi`).

  `id_mhs` and `id_matakuliah` are integers, sent inside `payload`. Returns
  `dataDp`, `dataCapaian`, and `dataKeputusan`.
  """
  @spec detail_evaluasi(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Error.t()}
  def detail_evaluasi(client, id_mhs, id_matakuliah) do
    Client.graphql(client, @detail_evaluasi_query, %{
      "idMhs" => id_mhs,
      "idMatakuliah" => id_matakuliah
    })
  end

  @doc """
  Fetches the UT and origin courses of one RPL evaluation (`detailMtkUtAsal`).

  `id_mhs` and `id_matakuliah` are integers, sent inside `payload`.
  """
  @spec detail_mtk_ut_asal(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Error.t()}
  def detail_mtk_ut_asal(client, id_mhs, id_matakuliah) do
    Client.graphql(client, @detail_mtk_ut_asal_query, %{
      "idMhs" => id_mhs,
      "idMatakuliah" => id_matakuliah
    })
  end

  @doc """
  Fetches the assessment status of one applicant (`cekStatusAssesment`).

  `id_mhs` is an integer, sent inside `payload`.
  """
  @spec cek_status_assesment(Client.t(), integer()) :: {:ok, map()} | {:error, Error.t()}
  def cek_status_assesment(client, id_mhs) do
    Client.graphql(client, @cek_status_assesment_query, %{"idMhs" => id_mhs})
  end

  @doc """
  Fetches the uploaded files of one recognition course (`listBerkasPerolehan`).

  `id_mhs` and `id_matakuliah` are integers, sent inside `payload`.
  """
  @spec list_berkas_perolehan(Client.t(), integer(), integer()) ::
          {:ok, map()} | {:error, Error.t()}
  def list_berkas_perolehan(client, id_mhs, id_matakuliah) do
    Client.graphql(client, @list_berkas_perolehan_query, %{
      "idMhs" => id_mhs,
      "idMatakuliah" => id_matakuliah
    })
  end

  @doc """
  Searches transfer courses for one applicant (`searchMtkTransfer`).

  `id_mhs` is an integer and `param` the search string, both sent inside
  `payload`.
  """
  @spec search_mtk_transfer(Client.t(), integer(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def search_mtk_transfer(client, id_mhs, param) do
    Client.graphql(client, @search_mtk_transfer_query, %{
      "idMhs" => id_mhs,
      "param" => param
    })
  end

  @doc """
  Fetches the grade and quality point scale of transfer recognition
  (`dataGradeAkTransfer`).

  Takes no variables.
  """
  @spec data_grade_ak_transfer(Client.t()) :: {:ok, map()} | {:error, Error.t()}
  def data_grade_ak_transfer(client),
    do: Client.graphql(client, @data_grade_ak_transfer_query)

  @doc """
  Fetches the alih kredit header of one student (`getPeragaanAlihKreditByNim`).

  `nim` is a required string. Use `peragaan_alih_kredit_by_nim_detail/3` with
  the returned `tanggal_sk` to list the courses.
  """
  @spec peragaan_alih_kredit_by_nim(Client.t(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def peragaan_alih_kredit_by_nim(client, nim) do
    Client.graphql(client, @peragaan_alih_kredit_by_nim_query, %{"nim" => nim})
  end

  @doc """
  Fetches the alih kredit courses of one student
  (`getPeragaanAlihKreditByNimDetail`).

  `nim` is a required string. `tanggal_sk` is a required ISO 8601 timestamp
  (GraphQL type `DateTime!`), for example `"2024-01-31T00:00:00.000Z"`.
  """
  @spec peragaan_alih_kredit_by_nim_detail(Client.t(), String.t(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def peragaan_alih_kredit_by_nim_detail(client, nim, tanggal_sk) do
    Client.graphql(client, @peragaan_alih_kredit_by_nim_detail_query, %{
      "nim" => nim,
      "tanggal_sk" => tanggal_sk
    })
  end

  @doc """
  Fetches the RPL courses an applicant asked to recognise
  (`getPeragaanAlihKreditAjuanMtkRplByNim`).

  `nim` is a required string.
  """
  @spec peragaan_alih_kredit_ajuan_mtk_rpl_by_nim(Client.t(), String.t()) ::
          {:ok, map()} | {:error, Error.t()}
  def peragaan_alih_kredit_ajuan_mtk_rpl_by_nim(client, nim) do
    Client.graphql(client, @peragaan_alih_kredit_ajuan_mtk_rpl_by_nim_query, %{"nim" => nim})
  end

  @doc """
  Fetches one sanggah submission in detail (`detailAjuanSanggah`).

  `id_mhs` is a required integer.
  """
  @spec detail_ajuan_sanggah(Client.t(), integer()) :: {:ok, map()} | {:error, Error.t()}
  def detail_ajuan_sanggah(client, id_mhs) do
    Client.graphql(client, @detail_ajuan_sanggah_query, %{"idMhs" => id_mhs})
  end

  @doc """
  Fetches the accepted and rejected courses of one sanggah
  (`matakuliahAjuanSanggahDibebaskan` and `matakuliahAjuanSanggahDitolak`).

  `id_mhs` is a required integer. One request returns both lists.
  """
  @spec matakuliah_ajuan_sanggah_dibebaskan(Client.t(), integer()) ::
          {:ok, map()} | {:error, Error.t()}
  def matakuliah_ajuan_sanggah_dibebaskan(client, id_mhs) do
    Client.graphql(client, @matakuliah_ajuan_sanggah_dibebaskan_query, %{"idMhs" => id_mhs})
  end

  defp stringify_keys(map), do: Map.new(map, fn {key, value} -> {to_string(key), value} end)
end
