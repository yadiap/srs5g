# Srs5g

Elixir client for the SRS5G GraphQL API, built on Req.

Covers the main GraphQL endpoint, the kelulusan GraphQL endpoint, the api-sia
file downloads, and the RPL asesor queries (`ASESOR_FAKULTAS` role).

## Installation

The package is not published on Hex. Add it by path:

```elixir
def deps do
  [
    {:srs5g, path: "../srs5g"}
  ]
end
```

Requires Elixir ~> 1.19 and Req ~> 0.7.5.

## Usage

```elixir
{:ok, client} = Srs5g.login(System.fetch_env!("SRS5G_EMAIL"), System.fetch_env!("SRS5G_PASSWORD"))

{:ok, page} = Srs5g.search_data_validasi(client, %{"tahap" => 1, "limit" => 10})
{:ok, pdf} = Srs5g.Sia.transkrip_sementara(client, "000000000")
```

`login/3` keeps the bearer token in the client; the token is hidden from
`inspect/1`. There is no refresh mutation: on a 401, call `login/3` again.

## SSO login

`login_sso/1` logs in with a My UT Microsoft account (`@ecampus.ut.ac.id`)
instead of a password. It uses the OAuth 2.0 device code flow, so no browser
redirect and no client secret are needed:

```elixir
{:ok, client} = Srs5g.login_sso()
# Buka https://microsoft.com/devicelogin lalu masukkan kode ABCD-1234.
```

Open the printed URL, enter the code, and sign in with your UT account. The
call returns once Microsoft confirms the sign-in. The token is the SRS session
token, the same one `login/3` returns.

Pass `:on_prompt`, a `fun/1` receiving the device response map, to show the code
your own way:

```elixir
{:ok, client} = Srs5g.login_sso(on_prompt: fn device -> IO.puts(device["user_code"]) end)
```

Defaults, overridable with `config :srs5g` or per call:

| Key | Value |
|-----|-------|
| `:sso_client_id` | `672c6df9-86ef-4a17-8d65-2eb769e82de9` |
| `:sso_authority` | `https://login.microsoftonline.com/common` |
| `:sso_scope` | `api://76107c8b-d45c-4cf9-a843-1d3e9031e5f6/access_as_user openid profile offline_access` |

The client ID and scope belong to UT. UT can disable device code on that app
registration at any time; if it does, `login_sso/1` returns
`{:error, %Srs5g.Error{}}` from the token endpoint. `Srs5g.Sso` exposes
`start_device_flow/1` and `wait_for_token/2` if you need the Microsoft tokens
themselves.

## Operation catalog

`Srs5g` has a hand-written function for the operations it documents below.
For everything else, `Srs5g.Catalog` holds every GraphQL operation the SRS5G
web app sends, extracted from the production bundle:

```elixir
{:ok, names} = Srs5g.Catalog.names(:query)

{:ok, data} =
  Srs5g.Catalog.run(client, "getAllFakultas", %{"limit" => 10, "skip" => 0})
```

1226 operations: 795 queries and 431 mutations. Each entry records the hosts
where the field exists and the status of the stored document. 606 documents
were validated against the live schema and run as-is. The rest are marked
`template` (built with JS string interpolation), `stale` (the schema dropped a
field they use), or `unverified` (mutations, never sent). `run/4` refuses
anything that cannot work and says why.

`api-sia` exposes a GraphQL endpoint whose schema differs from the main one:
some field names exist on both hosts with different return types. Pass
`:endpoint` (`:main`, `:kelulusan`, `:sia`) to pick the host.

The full list is in [`docs/graphql-operations.md`](docs/graphql-operations.md).

## Responses
Responses are raw decoded maps with string keys. The API mixes camelCase and
snake_case field names; keys are not renamed. Field aliases from the source
collection are kept, for example `tSkorMhs.idMhs`.

GraphQL `errors` return `{:error, %Srs5g.Error{}}` even when the HTTP status is
200. HTTP errors carry `:status`. Error messages do not include full response
bodies, which can contain student data.

## Hosts

| Module | Default URL |
|--------|-------------|
| `Srs5g` | `https://api-srs.ut.ac.id/backend-srs/api/graphql` |
| `Srs5g` (kelulusan operations) | `https://api-srs.ut.ac.id/kelulusan/api/graphql` |
| `Srs5g.Sia` (downloads) | `https://api-sia.ut.ac.id/global-rest/api/internal` |
| `Srs5g.Catalog` (`:sia` endpoint) | `https://api-sia.ut.ac.id/backend-sia/api/graphql` |

Override with `config :srs5g, base_url: ..., kelulusan_url: ..., sia_url: ...,
sia_graphql_url: ...` or with the matching options to `Srs5g.Client.new/1`.

## Operations and parameters

All functions take the client first and return `{:ok, map()}` or
`{:error, %Srs5g.Error{}}`. A function with no parameters sends an empty
variables object `%{}`.

Parameter maps use the GraphQL variable names, shown as string keys. Atom keys
work too; they are encoded as JSON strings. The library does not validate enum
values, so an invalid `orderBy`/`sort` comes back as a GraphQL error.

### Client

`Srs5g.Client.new/1` accepts:

| Option | Type | Default |
|--------|------|---------|
| `:token` | string or nil | nil |
| `:base_url` | string | main SRS URL |
| `:kelulusan_url` | string | kelulusan URL |
| `:sia_url` | string | api-sia URL |
| `:sia_graphql_url` | string | api-sia GraphQL URL |
| `:req_options` | keyword | `[]` |

`Srs5g.login/3` takes `email`, `password`, and the same options as
`Client.new/1` except `:token`.

### Main GraphQL

| Function | Parameters |
|----------|------------|
| `upbjj/1` | none |
| `program_studi/1` | none |
| `waktu_validasi/1` | none |
| `waktu_validasi_sanggah_rpl/1` | none |
| `ajuan_sanggah/1` | none |
| `laporan_ajuan_sanggah/2` | `is_proccess`, boolean, sent inline in the query. `true` in the source collection. |
| `data_pribadi_valid/2` | parameter map, see below |
| `search_data_validasi/2` | parameter map, see below |
| `peragaan_dp_by_params/2` | `nim`, string, sent as the `$nim` variable |
| `all_bill_mhs/2` | `nim`, string, sent inline in the query |

`data_pribadi_valid(client, params)` accepts `orderBy`, `limit`, `sort`, `skip`,
`search`, and `tahap`. Defaults:

```elixir
%{"limit" => 10, "skip" => 0, "search" => "", "sort" => nil, "tahap" => 1}
```

`orderBy` is not sent unless you pass it. `limit`, `skip`, and `tahap` are
integers. `orderBy` and `sort` are enum strings defined by the API.

`search_data_validasi(client, params)` accepts `search`, `limit`, `skip`,
`orderBy`, `sort`, `tahap`, and `laporan`. Defaults:

```elixir
%{
  "search" => "",
  "limit" => 10,
  "skip" => 0,
  "sort" => nil,
  "tahap" => 1,
  "laporan" => true
}
```

`search`, `limit`, and `skip` are required by GraphQL and are always filled
from the defaults. The collection notes that `laporan: true` allows checking
tahap 1 and 2.

Example:

```elixir
{:ok, page} =
  Srs5g.search_data_validasi(client, %{
    "search" => "123456789",
    "limit" => 25,
    "skip" => 0,
    "tahap" => 1,
    "laporan" => false
  })
```

### RPL asesor GraphQL

The web app shows these pages only to the `ASESOR_FAKULTAS` role (FHISIP
asesor). Another role gets an empty list or a domain error, so an empty
result is not proof that the query is wrong.

| Function | Parameters |
|----------|------------|
| `data_assesment_rpl/1` | none. RPL assessment list. |
| `data_assesment_perolehan/1` | none. Recognition list; adds `KodePTAsal` and `KodePSAsal`. |
| `data_mtk_assesment_transfer/2` | `id_mhs` integer |
| `data_mtk_formulir/3` | `id_mhs` integer, `force_validation` boolean (both required) |
| `existing_match_results/2` | `id_mhs` integer (required) |
| `detail_evaluasi/3` | `id_mhs` integer, `id_matakuliah` integer |
| `detail_mtk_ut_asal/3` | `id_mhs` integer, `id_matakuliah` integer |
| `cek_status_assesment/2` | `id_mhs` integer |
| `list_berkas_perolehan/3` | `id_mhs` integer, `id_matakuliah` integer |
| `search_mtk_transfer/3` | `id_mhs` integer, `param` search string |
| `data_grade_ak_transfer/1` | none. Grade to quality point scale. |
| `peragaan_alih_kredit_by_nim/2` | `nim` string (required) |
| `peragaan_alih_kredit_by_nim_detail/3` | `nim` string (required), `tanggal_sk` ISO 8601 string (required, `DateTime!`) |
| `peragaan_alih_kredit_ajuan_mtk_rpl_by_nim/2` | `nim` string (required) |
| `detail_ajuan_sanggah/2` | `id_mhs` integer (required) |
| `matakuliah_ajuan_sanggah_dibebaskan/2` | `id_mhs` integer (required). Returns accepted and rejected lists in one request. |

Example: an asesor opens one applicant, then one course.

```elixir
{:ok, %{"getDataAssesmentRpl" => %{"data" => [row | _]}}} =
  Srs5g.data_assesment_rpl(client)

{:ok, courses} = Srs5g.data_mtk_assesment_transfer(client, row["idMhs"])

{:ok, %{"getDataMtkAssesmentTransfer" => %{"data" => [course | _]}}} = courses

{:ok, evaluation} =
  Srs5g.detail_evaluasi(client, row["idMhs"], course["idMatakuliah"])
```

`peragaan_alih_kredit_by_nim/2` returns a `tanggal_sk`; pass it to
`peragaan_alih_kredit_by_nim_detail/3`:

```elixir
{:ok, %{"getPeragaanAlihKreditByNim" => %{"dataPeragaanAlihKreditHeader" => [h | _]}}} =
  Srs5g.peragaan_alih_kredit_by_nim(client, "043000001")

{:ok, detail} =
  Srs5g.peragaan_alih_kredit_by_nim_detail(client, "043000001", h["tanggal_sk"])
```

### Kelulusan GraphQL

| Function | Parameters |
|----------|------------|
| `log_gagal_entry_yudisium/2` | payload map: `kodeProdi` string, `masa` string, `tahap` integer or nil. Sent as `%{"payload" => payload}`. |
| `data_entry_yudisium/2` | flat map: `masa` string (required), `kodeProdi` string (required), `tahap` integer or nil. |
| `check_data_penjaringan_1on1/3` | `nim` string and `masa` string. Both are sent inline and escaped. |
| `data_drop_mata_kuliah/2` | `nim` string, sent inline and escaped. |
| `info_entry_yudisium/2` | payload map sent as `%{"payload" => payload}`. The source sample uses `kodeProgramStudi` string and `masa` string. |
| `update_ipk_1_1/2` | `nim` string, sent as the `$nim` variable. This writes data. |

Examples:

```elixir
{:ok, logs} =
  Srs5g.log_gagal_entry_yudisium(client, %{
    "kodeProdi" => "51",
    "masa" => "20261",
    "tahap" => nil
  })

{:ok, rows} =
  Srs5g.data_entry_yudisium(client, %{
    "kodeProdi" => "51",
    "masa" => "20261",
    "tahap" => nil
  })
```

### api-sia downloads

Both return `{:ok, binary}` with the file body.

| Function | Parameters |
|----------|------------|
| `Srs5g.Sia.transkrip_sementara/3` | `nim` string, `type` string, default `"rpl"`. Sent as query params. |
| `Srs5g.Sia.get_berkas/3` | `transkrip_id` and `jenis_id`, each matching `~r/^[A-Za-z0-9_-]+$/`; sent as path segments. Invalid ids return `{:error, %Srs5g.Error{}}`. |

## Pagination

`data_pribadi_valid/2` and `search_data_validasi/2` are offset based. Defaults
are `limit: 10`, `skip: 0`. The source collection's `getDataPribadiValid`
sample used `skip: 1`, which looks like an off-by-one; pass `skip` explicitly
if you need the old behaviour.

## Mutation

`update_ipk_1_1/2` writes data on the server. The library never calls it on its
own. GraphQL POSTs run with automatic retries disabled, so a mutation cannot be
replayed by the transport. GET downloads keep Req's safe retry.

## Tests

```bash
mix test
```

Tests use Bypass. No live API calls, credentials, or student data are needed.