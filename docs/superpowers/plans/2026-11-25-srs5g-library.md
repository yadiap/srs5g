# SRS5G Elixir Client Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a small Elixir client for the SRS5G GraphQL API using Req 0.7, wrapping every operation in the current Bruno collection that has a non-empty body, plus the two api-sia file downloads.

**Architecture:** One transport module (`Srs5g.Client`) builds a Req request, sends `{"query", "variables"}` as JSON, and maps responses to `{:ok, data}` or `{:error, %Srs5g.Error{}}`. One public API module (`Srs5g`) holds the GraphQL documents and one function per operation; `login/3` returns a client carrying the bearer token. `Srs5g.Sia` covers the two plain HTTP GET downloads on the api-sia host. No typed structs: the collection has no schema, so operations return the decoded map (or binary body for downloads) with string keys.

**Tech Stack:** Elixir ~> 1.19, Req ~> 0.7.5, Jason ~> 1.4, Bypass ~> 2.1 (test), ExDoc (dev).

**Spec:** `~/Downloads/SRS5G-documentation.html` (Bruno collection; decoded copy used during design).

## Global Constraints

- Base URL: `https://api-srs.ut.ac.id/backend-srs/api/graphql`.
- Kelulusan URL: `https://api-srs.ut.ac.id/kelulusan/api/graphql`.
- api-sia URL: `https://api-sia.ut.ac.id/global-rest/api/internal`.
- Auth: `authorization: Bearer <token>`; token comes from `loginUser`, shared by all three hosts.
- No credentials or real student NIMs in the repo, tests, examples, or fixtures. Use fake values such as `"000000000"` and `"user@example.test"`.
- The updated collection has no `baseUrl` environment variable even though most items still use `{{baseUrl}}`; use the known URL above.
- Do not wrap `findDataValidasi`: it was removed in the updated collection.
- `getLogGagalEntryYudisium` appears twice (seq 10 and 12) with the same query and different sample variables. Implement it once.
- Do not add `absinthe_client`; plain Req JSON is enough.
- Query text and variable names are copied verbatim from the collection. Field names are camelCase or snake_case as written there.
- Return raw maps. Do not invent structs or atomize unbounded response keys.
- `update_ipk_1_1/2` mutates server data. Keep it, document that, and never call it from tests against a live host.

## Review Focus

- A 200 response containing `errors` must return `{:error, %Srs5g.Error{}}`, even when `data` is also present.
- A non-JSON body (proxy HTML, empty body) must return a clean error, not raise.
- Missing optional variables must be sent as `null`/defaults, and `searchDataValidasi` must still receive its required `search`, `limit`, and `skip`.
- All kelulusan operations and `update_ipk_1_1/2` must post to the kelulusan URL, not the main URL.
- A login response without a string token must return an error tuple, not raise or put `nil` in the client.
- `check_data_penjaringan_1on1/3` takes scalar `nim` and `masa` arguments inline; the collection sends no variables object for it.

---

### Task 1: Scaffold and transport

**Files:**
- Create: `srs5g/mix.exs`, `srs5g/.formatter.exs`, `srs5g/.gitignore`, `srs5g/config/config.exs`
- Create: `srs5g/lib/srs5g/error.ex`
- Create: `srs5g/lib/srs5g/client.ex`
- Test: `srs5g/test/support/http_case.ex` (enable `test/support` in `elixirc_paths/1`)
- Test: `srs5g/test/srs5g/client_test.exs`
- Test: `srs5g/test/test_helper.exs`

**Interfaces:**
- Consumes: nothing.
- Produces:
  - `Srs5g.Error` exception with `:message`, `:status`, `:errors`.
  - `Srs5g.Error.new(message_or_exception_or_errors) :: t()`.
  - `Srs5g.Error.from_response(status :: integer(), body :: term()) :: t()`.
  - `Srs5g.Client.new(opts :: keyword()) :: %Srs5g.Client{token, base_url, kelulusan_url, sia_url, req_options}`; opts `:token`, `:base_url`, `:kelulusan_url`, `:sia_url`, `:req_options`.
  - `Srs5g.Client.graphql(client, query :: String.t(), variables :: map(), opts :: keyword()) :: {:ok, map() | nil} | {:error, Srs5g.Error.t()}`; opts `:endpoint` is `:main` (default) or `:kelulusan`.
  - `Srs5g.Client.get(client, url :: String.t(), opts :: keyword()) :: {:ok, Req.Response.t()} | {:error, Srs5g.Error.t()}` for non-GraphQL downloads; opts are passed to `Req.get/2`.

- [ ] **Step 1: Scaffold the project**

Run in `/Users/yadi/Workspaces/elixir`:

```bash
mix new srs5g
cd srs5g
git init
```

In `mix.exs`, set `elixir: "~> 1.19"` and:

```elixir
defp deps do
  [
    {:req, "~> 0.7.5"},
    {:jason, "~> 1.4"},
    {:bypass, "~> 2.1", only: :test},
    {:ex_doc, "~> 0.40", only: :dev, runtime: false}
  ]
end
```

Add `elixirc_paths/1` returning `["lib", "test/support"]` in `:test` and `["lib"]` otherwise. Create `config/config.exs`:

```elixir
import Config

config :srs5g,
  base_url: "https://api-srs.ut.ac.id/backend-srs/api/graphql",
  kelulusan_url: "https://api-srs.ut.ac.id/kelulusan/api/graphql",
  sia_url: "https://api-sia.ut.ac.id/global-rest/api/internal"
```

Delete the generated `lib/srs5g.ex` placeholder and `test/srs5g_test.exs`; later tasks replace them.

- [ ] **Step 2: Write failing transport tests**

Create `test/support/http_case.ex`:

```elixir
defmodule Srs5g.HTTPCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      import Srs5g.HTTPCase
      alias Srs5g.Client
    end
  end

  def client(bypass, opts \\ []) do
    Srs5g.Client.new(
      Keyword.merge(
        [
          base_url: "http://localhost:#{bypass.port}/graphql",
          kelulusan_url: "http://localhost:#{bypass.port}/kelulusan/api/graphql",
          sia_url: "http://localhost:#{bypass.port}/sia/api/internal"
        ],
        opts
      )
    )
  end

  def respond(bypass, body, status \\ 200) do
    test_pid = self()

    Bypass.stub(bypass, "POST", "/*path", fn conn ->
      {:ok, raw, conn} = Plug.Conn.read_body(conn)
      send(test_pid, {:request, Jason.decode!(raw), Plug.Conn.get_req_header(conn, "authorization")})

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(status, if(is_binary(body), do: body, else: Jason.encode!(body)))
    end)
  end
end
```

Create `test/srs5g/client_test.exs` covering:

```elixir
test "posts query and variables as JSON with bearer token" do
  # respond with %{"data" => %{"ok" => true}}
  # assert {:ok, %{"ok" => true}} = Client.graphql(client, "query { ok }", %{"a" => 1})
  # assert_received {:request, %{"query" => "query { ok }", "variables" => %{"a" => 1}}, headers}
  # assert headers == ["Bearer test-token"]
end

test "returns graphql errors as error" do
  # body %{"errors" => [%{"message" => "Not authorized"}]}, status 200
  # assert {:error, %Srs5g.Error{message: "Not authorized"}} = ...
end

test "returns http errors with status" do
  # status 500, body %{"message" => "boom"}
  # assert {:error, %Srs5g.Error{status: 500}} = ...
end

test "returns error on non-JSON body" do
  # body "<html>bad gateway</html>", content-type application/json
  # assert {:error, %Srs5g.Error{}} = ...
end

test "uses kelulusan url when endpoint is :kelulusan" do
  # assert request path sent to /kelulusan/api/graphql
end
```

Use `Bypass.open()` and `on_exit(fn -> Bypass.verify_expects() end)` only when using `expect`. Assert headers from the captured `{:request, body, headers}` message.

- [ ] **Step 3: Run tests to verify they fail**

Run: `mix test test/srs5g/client_test.exs`
Expected: FAIL, `Srs5g.Client` / `Srs5g.Error` undefined.

- [ ] **Step 4: Implement `Srs5g.Error`**

```elixir
defmodule Srs5g.Error do
  defexception [:message, :status, :errors]
end
```

Implement `new/1`:
- binary → `%__MODULE__{message: binary}`
- exception struct → message from `Exception.message/1`
- list of GraphQL error maps → join their `"message"` values with `"; "`, keep list in `:errors`

Implement `from_response/2`: store status; message is `"HTTP #{status}"` plus joined GraphQL messages when present. Do not embed the full response body: it can contain student PII.

- [ ] **Step 5: Implement `Srs5g.Client`**

`new/1` reads defaults with `Application.get_env(:srs5g, :base_url)`, `:kelulusan_url`, and `:sia_url`, merges opts, and builds no Req struct yet (keep `req_options`). Add `@derive {Inspect, except: [:token]}` to the struct so tokens never appear in logs or crash reports.

`graphql/4`:
- pick URL by `:endpoint` (`:main` or `:kelulusan`)
- `Req.new(headers: [{"authorization", "Bearer #{token}"}], retry: false, receive_timeout: 60_000)` plus `req_options`; omit the header when `token` is `nil`
- `Req.post(req, url: url, json: %{query: query, variables: variables})`
- 2xx: decode map body; GraphQL `errors` non-empty → `{:error, Error.new(errors)}`; `"data"` present → `{:ok, data}` (may be `nil`); otherwise error
- 2xx binary body: `Jason.decode/1`, decode error → `{:error, Error.new("invalid JSON response")}`
- non-2xx: `{:error, Error.from_response(status, body)}`
- Req error: `{:error, Error.new(exception)}`

`get/3`: same headers and `req_options`, default `receive_timeout: 60_000`, `Req.get(req, Keyword.merge([url: url], opts))`; `{:ok, response}` on 2xx, `{:error, Error.from_response(status, body)}` on non-2xx, `{:error, Error.new(exception)}` on transport error.

- [ ] **Step 6: Run tests to verify they pass**

Run: `mix test test/srs5g/client_test.exs`
Expected: PASS, 5 tests.

- [ ] **Step 7: Commit**

```bash
git add mix.exs mix.lock config lib test
git commit -m "feat: add SRS5G Req transport"
```

---

### Task 2: Login

**Files:**
- Create: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/auth_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.new/1`, `Srs5g.Client.graphql/4`, `Srs5g.Error`.
- Produces: `Srs5g.login(email :: String.t(), password :: String.t(), opts :: keyword()) :: {:ok, Srs5g.Client.t()} | {:error, Srs5g.Error.t()}`.

- [ ] **Step 1: Write failing login tests**

```elixir
test "sends loginUser mutation and returns client with token" do
  # respond %{"data" => %{"loginUser" => "jwt-token"}}
  # assert {:ok, %Srs5g.Client{token: "jwt-token"}} =
  #          Srs5g.login("user@example.test", "secret", base_url: ...)
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ "mutation loginUser($user: LoginPayload!)"
  # assert variables == %{"user" => %{"email" => "user@example.test", "password" => "secret"}}
end

test "returns error when login response has no token" do
  # respond %{"data" => %{"loginUser" => nil}}
  # assert {:error, %Srs5g.Error{}} = Srs5g.login(...)
end
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/auth_test.exs`
Expected: FAIL, `Srs5g.login/3` undefined.

- [ ] **Step 3: Implement login**

Use this exact mutation:

```graphql
mutation loginUser($user: LoginPayload!) { loginUser(user: $user) }
```

Build client with `base_url`/`kelulusan_url`/`req_options` from opts, call `graphql/4`, then:
- `{:ok, %{"loginUser" => token}} when is_binary(token)` → `{:ok, %{client | token: token}}`
- other success → `{:error, Srs5g.Error.new("unexpected login response")}`
- error passes through

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/auth_test.exs`
Expected: PASS, 2 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/auth_test.exs
git commit -m "feat: add loginUser auth"
```

---

### Task 3: Filter and validation-window queries

**Files:**
- Modify: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/queries_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.graphql/4`.
- Produces:
  - `Srs5g.upbjj(client)`
  - `Srs5g.program_studi(client)`
  - `Srs5g.waktu_validasi(client)`
  - `Srs5g.waktu_validasi_sanggah_rpl(client)`
  - `Srs5g.laporan_ajuan_sanggah(client, is_proccess :: boolean())`
  - `Srs5g.ajuan_sanggah(client)`

All return `{:ok, map()} | {:error, Srs5g.Error.t()}`.

- [ ] **Step 1: Write failing tests**

One test per function. Each asserts the sent `query` contains the operation name and the returned data is passed through.

```elixir
test "upbjj/1 selects filter fields" do
  # respond %{"data" => %{"getAllUpbjjForFilter" => [%{"id" => 1}]}}
  # assert {:ok, %{"getAllUpbjjForFilter" => [%{"id" => 1}]}} = Srs5g.upbjj(client)
  # assert_received {:request, %{"query" => query}, _headers}
  # assert query =~ "getAllUpbjjForFilter"
  # assert query =~ "kodeUpbjj"
end
```

Tests also cover:
- `program_studi/1` contains `getAllProgramStudiForFilter`, `kodeProgramStudi`.
- `waktu_validasi/1` contains `getWaktuValidasi` and `jadwalTutupRegistrasiMtk`.
- `waktu_validasi_sanggah_rpl/1` contains `getWaktuValidasiSanggahRPL`.
- `laporan_ajuan_sanggah(client, true)` sends `getLaporanAjuanSanggah(isProccess: true)` and `variables == %{}`; `false` sends `isProccess: false`.
- `ajuan_sanggah/1` contains `query AjuanSanggah`, `ajuanSanggah`, and `terdaftar_pada_tanggal`; variables are `%{}`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/queries_test.exs`
Expected: FAIL, functions undefined.

- [ ] **Step 3: Implement the six functions**

Copy these documents verbatim.

`upbjj/1`:

```graphql
query {
  getAllUpbjjForFilter {
    id
    kodeUpbjj
    namaUpbjj
  }
}
```

`program_studi/1`:

```graphql
query {
  getAllProgramStudiForFilter {
    id
    kodeProgramStudi
    namaProgramStudi
  }
}
```

`waktu_validasi/1` and `waktu_validasi_sanggah_rpl/1` use the same selection with their own field: `tanggalSekarang`, `masaValidasi`, `jadwalBukaValidasi`, `jadwalTutupValidasi`, `jadwalBukaRegistrasiMtk`, `jadwalTutupRegistrasiMtk`.

`laporan_ajuan_sanggah/2`, with `isProccess` interpolated as a GraphQL boolean and variables `%{}`:

```graphql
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
```

`ajuan_sanggah/1`, variables `%{}`:

```graphql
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/queries_test.exs`
Expected: PASS, 6 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/queries_test.exs
git commit -m "feat: add filter and validation-window queries"
```

---

### Task 4: Paged validation queries

**Files:**
- Modify: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/paged_queries_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.graphql/4`, `Srs5g.Error`.
- Produces:
  - `Srs5g.data_pribadi_valid(client, params :: map())` with keys `orderBy`, `limit`, `sort`, `skip`, `search`, `tahap`.
  - `Srs5g.search_data_validasi(client, params :: map())` with keys `search`, `limit`, `skip`, `orderBy`, `sort`, `tahap`, `laporan`.
  - Defaults: `data_pribadi_valid` sends `%{"limit" => 10, "skip" => 0, "search" => "", "sort" => nil, "tahap" => 1}`; `search_data_validasi` sends `%{"search" => "", "limit" => 10, "skip" => 0, "sort" => nil, "tahap" => 1, "laporan" => true}`.
  - Caller params override defaults with `Map.merge/2`.

- [ ] **Step 1: Write failing tests**

```elixir
test "data_pribadi_valid/2 sends pagination defaults and selection" do
  # respond %{"data" => %{"getDataPribadiValid" => %{"totalItems" => 0}}}
  # assert {:ok, %{"getDataPribadiValid" => %{"totalItems" => 0}}} = Srs5g.data_pribadi_valid(client)
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ "query getDataPribadiValid"
  # assert query =~ "dpSementaraInfoUt"
  # assert variables == %{"limit" => 10, "skip" => 0, "search" => "", "sort" => nil, "tahap" => 1}
end

test "data_pribadi_valid/2 lets caller override params" do
  # Srs5g.data_pribadi_valid(client, %{"tahap" => 2, "skip" => 20})
  # assert variables["tahap"] == 2 and variables["skip"] == 20
end

test "search_data_validasi/2 sends required variables" do
  # assert variables == %{
  #   "search" => "", "limit" => 10, "skip" => 0,
  #   "sort" => nil, "tahap" => 1, "laporan" => true
  # }
end

test "search_data_validasi/2 enables laporan override" do
  # Srs5g.search_data_validasi(client, %{"laporan" => false, "limit" => 50})
end
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/paged_queries_test.exs`
Expected: FAIL, functions undefined.

- [ ] **Step 3: Implement both functions**

`data_pribadi_valid/2` uses this exact document:

```graphql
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
```

`search_data_validasi/2` uses this exact document:

```graphql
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/paged_queries_test.exs`
Expected: PASS, 4 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/paged_queries_test.exs
git commit -m "feat: add paged validation queries"
```

---

### Task 5: Kelulusan queries

**Files:**
- Modify: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/kelulusan_queries_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.graphql/4`.
- Produces, each returning `{:ok, map()} | {:error, Srs5g.Error.t()}` and posting to `endpoint: :kelulusan`:
  - `Srs5g.log_gagal_entry_yudisium(client, payload :: map())` sends `%{"payload" => payload}`.
  - `Srs5g.data_entry_yudisium(client, params :: map())` sends `params` directly, keys `masa`, `kodeProdi`, `tahap`.
  - `Srs5g.check_data_penjaringan_1on1(client, nim :: String.t(), masa :: String.t())` inlines both strings in the query and sends `%{}`.
  - `Srs5g.data_drop_mata_kuliah(client, nim :: String.t())` inlines `nim` and sends `%{}`.
  - `Srs5g.info_entry_yudisium(client, payload :: map())` sends `%{"payload" => payload}`.

- [ ] **Step 1: Write failing tests**

Representative test:

```elixir
test "log_gagal_entry_yudisium/2 posts payload to kelulusan endpoint" do
  # respond %{"data" => %{"getLogGagalEntryYudisium" => []}}
  # assert {:ok, %{"getLogGagalEntryYudisium" => []}} =
  #          Srs5g.log_gagal_entry_yudisium(client, %{"kodeProdi" => "51", "masa" => "20261", "tahap" => nil})
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ "query GetLogGagalEntryYudisium($payload: ArgEnrtyYudisum)"
  # assert variables == %{"payload" => %{"kodeProdi" => "51", "masa" => "20261", "tahap" => nil}}
end
```

Also cover:
- `data_entry_yudisium/2` query contains `query getDataEntryYudisium`; variables are the flat params map, not wrapped in `"payload"`.
- `check_data_penjaringan_1on1(client, "000000000", "20261")` query contains `CheckDataPenjaringan1on1(nim: "000000000", masa: "20261")` and `sks_dp`; variables `%{}`.
- `data_drop_mata_kuliah(client, "000000000")` query contains `getDataDropMataKuliah(nim: "000000000")` and both `dataMataKuliah` and `dataMataKuliahDrop`.
- `info_entry_yudisium/2` query contains `GetInfoEntryYudisium($payload: InfoEntryYudisiumArgs!)`; variables `%{"payload" => payload}`.
- Every test stubs `Bypass.expect(bypass, "POST", "/kelulusan/api/graphql", ...)` so a wrong endpoint fails.

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/kelulusan_queries_test.exs`
Expected: FAIL, functions undefined.

- [ ] **Step 3: Implement with the exact documents**

`log_gagal_entry_yudisium/2`:

```graphql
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
```

`data_entry_yudisium/2`:

```graphql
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
```

`check_data_penjaringan_1on1/3`, with `nim` and `masa` interpolated as GraphQL string literals (use `Jason.encode!/1`, not `inspect/1`; JSON string escaping is valid GraphQL):

```graphql
query {
  CheckDataPenjaringan1on1(nim: NIM, masa: MASA) {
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
```

`data_drop_mata_kuliah/2`, with `nim` interpolated with `Jason.encode!/1`:

```graphql
query {
  getDataDropMataKuliah(nim: NIM) {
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
```

`info_entry_yudisium/2`:

```graphql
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/kelulusan_queries_test.exs`
Expected: PASS, 5 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/kelulusan_queries_test.exs
git commit -m "feat: add kelulusan queries"
```

---

### Task 6: IPK mutation

**Files:**
- Modify: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/kelulusan_mutation_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.graphql/4`.
- Produces: `Srs5g.update_ipk_1_1(client, nim :: String.t()) :: {:ok, map()} | {:error, Srs5g.Error.t()}`; sends `%{"nim" => nim}` to `endpoint: :kelulusan`.

- [ ] **Step 1: Write failing test**

```elixir
test "update_ipk_1_1/2 sends nim and returns message" do
  # respond %{"data" => %{"updateIPK1_1" => %{"message" => "ok"}}}
  # assert {:ok, %{"updateIPK1_1" => %{"message" => "ok"}}} = Srs5g.update_ipk_1_1(client, "000000000")
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ "mutation updateIpk1_1($nim: String!)"
  # assert query =~ "updateIPK1_1(nim: $nim)"
  # assert variables == %{"nim" => "000000000"}
end
```

Stub `POST /kelulusan/api/graphql`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mix test test/srs5g/kelulusan_mutation_test.exs`
Expected: FAIL, function undefined.

- [ ] **Step 3: Implement with the exact document**

```graphql
mutation updateIpk1_1($nim: String!) {
  updateIPK1_1(nim: $nim) {
    message
  }
}
```

Add a `@doc` warning that this mutation writes data on the server.

- [ ] **Step 4: Run test to verify it passes**

Run: `mix test test/srs5g/kelulusan_mutation_test.exs`
Expected: PASS, 1 test.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/kelulusan_mutation_test.exs
git commit -m "feat: add updateIPK1_1 mutation"
```

---

### Task 7: Additional main-endpoint queries

**Files:**
- Modify: `srs5g/lib/srs5g.ex`
- Test: `srs5g/test/srs5g/extra_queries_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.graphql/4`.
- Produces:
  - `Srs5g.peragaan_dp_by_params(client, nim :: String.t())` sends `%{"nim" => nim}`.
  - `Srs5g.all_bill_mhs(client, nim :: String.t())` inlines `nim` and sends `%{}`.

Both post to the main endpoint.

- [ ] **Step 1: Write failing tests**

```elixir
test "peragaan_dp_by_params/2 sends nim variable" do
  # respond %{"data" => %{"getPeragaanDpByParams" => %{"nim" => "000000000"}}}
  # assert {:ok, _} = Srs5g.peragaan_dp_by_params(client, "000000000")
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ "query getPeragaanDpByParams($nim: String)"
  # assert query =~ "validatorVervalDua"
  # assert variables == %{"nim" => "000000000"}
end

test "all_bill_mhs/2 inlines nim" do
  # assert {:ok, _} = Srs5g.all_bill_mhs(client, "000000000")
  # assert_received {:request, %{"query" => query, "variables" => variables}, _headers}
  # assert query =~ ~s(getAllBillMhs(payload: { nim: "000000000" }))
  # assert query =~ "tagihanSaatIni"
  # assert variables == %{}
end
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/extra_queries_test.exs`
Expected: FAIL, functions undefined.

- [ ] **Step 3: Implement with the exact documents**

`peragaan_dp_by_params/2`:

```graphql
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
```

`all_bill_mhs/2`, with `nim` interpolated with `Jason.encode!/1`:

```graphql
query {
  getAllBillMhs(payload: { nim: NIM }) {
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/extra_queries_test.exs`
Expected: PASS, 2 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g.ex test/srs5g/extra_queries_test.exs
git commit -m "feat: add peragaan DP and billing queries"
```

---

### Task 8: api-sia file downloads

**Files:**
- Create: `srs5g/lib/srs5g/sia.ex`
- Test: `srs5g/test/srs5g/sia_test.exs`

**Interfaces:**
- Consumes: `Srs5g.Client.get/3`, `Srs5g.Error`.
- Produces:
  - `Srs5g.Sia.transkrip_sementara(client, nim :: String.t(), type :: String.t()) :: {:ok, binary()} | {:error, Srs5g.Error.t()}`
  - `Srs5g.Sia.get_berkas(client, transkrip_id :: String.t(), jenis_id :: String.t()) :: {:ok, binary()} | {:error, Srs5g.Error.t()}`

- [ ] **Step 1: Write failing tests**

```elixir
test "transkrip_sementara/3 gets PDF with query params" do
  # Bypass.expect(bypass, "GET", "/sia/api/internal/cetak-transkip-sementara", fn conn ->
  #   assert conn.query_string == "nim=000000000&type=rpl"
  #   Plug.Conn.resp(conn, 200, "%PDF")
  # end)
  # assert {:ok, "%PDF"} = Srs5g.Sia.transkrip_sementara(client, "000000000", "rpl")
end

test "get_berkas/3 builds path from ids" do
  # Bypass.expect(bypass, "GET", "/sia/api/internal/get-berkas-admisi/transkrip/123/8", ...)
  # assert {:ok, _} = Srs5g.Sia.get_berkas(client, "123", "8")
end

test "returns error on non-2xx" do
  # status 404; assert {:error, %Srs5g.Error{status: 404}} = ...
end

test "rejects ids that are not simple path segments" do
  # assert {:error, %Srs5g.Error{}} = Srs5g.Sia.get_berkas(client, "../admin", "8")
end
```

Default `type` to `"rpl"` in the signature so `transkrip_sementara(client, nim)` works; document it.

- [ ] **Step 2: Run tests to verify they fail**

Run: `mix test test/srs5g/sia_test.exs`
Expected: FAIL, module undefined.

- [ ] **Step 3: Implement**

`transkrip_sementara/3` calls `Client.get(client, client.sia_url <> "/cetak-transkip-sementara", params: [nim: nim, type: type])`.

`get_berkas/3` validates each id with `~r/^[A-Za-z0-9_-]+$/` (return `{:error, Error.new("invalid id")}` otherwise) and calls `Client.get(client, client.sia_url <> "/get-berkas-admisi/transkrip/#{transkrip_id}/#{jenis_id}")`. The sample path is `.../transkrip/1142197/8`.

Both: 2xx → `{:ok, response.body}`; non-2xx → `{:error, Error.from_response(status, body)}`; transport error passes through.

- [ ] **Step 4: Run tests to verify they pass**

Run: `mix test test/srs5g/sia_test.exs`
Expected: PASS, 4 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/srs5g/sia.ex test/srs5g/sia_test.exs
git commit -m "feat: add api-sia downloads"
```

---

### Task 9: Docs and final verification

**Files:**
- Create: `srs5g/README.md`
- Modify: `srs5g/lib/srs5g.ex` (`@moduledoc`)

**Interfaces:**
- Consumes: complete public API from Tasks 2-8.
- Produces: install and usage documentation.

- [ ] **Step 1: Write README usage**

Show:

```elixir
{:ok, client} = Srs5g.login(System.fetch_env!("SRS5G_EMAIL"), System.fetch_env!("SRS5G_PASSWORD"))
{:ok, page} = Srs5g.search_data_validasi(client, %{"tahap" => 1, "limit" => 10})
{:ok, pdf} = Srs5g.Sia.transkrip_sementara(client, "000000000")
```

State that responses are raw decoded maps, that pagination starts at `skip: 0`, and that the collection's `skip: 1` sample looked like an off-by-one. Document the three hosts (main, kelulusan, api-sia), that `login/3` is the only credential entry point, that a 401 means re-run `login/3` because there is no refresh mutation, and that `update_ipk_1_1/2` writes data on the server. Do not include any real email, password, or student NIM.

- [ ] **Step 2: Run format and full test suite**

Run:

```bash
mix format --check-formatted
mix test
```

Expected: format check exits 0; all tests pass with no warnings from `mix compile --warnings-as-errors`.

Run `mix compile --warnings-as-errors` as part of this step.

- [ ] **Step 3: Commit**

```bash
git add README.md lib/srs5g.ex
git commit -m "docs: document SRS5G client usage"
```

---

## Notes for the executor

- The collection's `getDataPribadiValid` sample passes `skip: 1`; this plan defaults to `0` and notes the discrepancy in the README.
- `loginUser` returns a bare token string, not an object.
- `findDataValidasi` was removed from the updated collection; do not implement it.
- `getLogGagalEntryYudisium` is duplicated in the collection (seq 10 and 12). Implement it once.
- No live API calls are required or permitted in tests; Bypass covers all HTTP behavior.
- Req's default retry only covers GET/HEAD. `graphql/4` still sets `retry: false` so `updateIPK1_1` can never be replayed.
- All three hosts inherit the same bearer token in the collection. Whether api-sia accepts it, or redirects to storage, is not verifiable without a live call; surface the HTTP error.
- Req follows redirects by default and drops `authorization` on cross-host redirects. Downloads rely on that.
- There is no token refresh mutation. On 401 the caller must call `login/3` again; document it.
- `searchDataValidasi` has a duplicate `updatedAt` selection in the collection; the plan keeps one. GraphQL permits the duplicate, so either form works.
- `laporan` in `searchDataValidasi` means "can check tahap 1 and 2" per the collection comment.
- `getDataEntryYudisium` takes flat variables; `getLogGagalEntryYudisium` and `getInfoEntryYudisium` wrap their input in `"payload"`.
- `checkDataPenjaringan1on1`, `getDataDropMataKuliah`, and `getAllBillMhs` inline their `nim` (and `masa` for the first) in the query text and send no variables. Escape with `Jason.encode!/1`.
- The collection's `{{baseUrl}}` variable is no longer defined; the plan uses the last documented value.
- Do not log full HTTP bodies: they can contain student PII. `Srs5g.Error` carries status and GraphQL messages only.