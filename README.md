# Srs5g

Elixir client for the SRS5G GraphQL API, built on Req.

Covers the main GraphQL endpoint, the kelulusan GraphQL endpoint, and the
api-sia file downloads.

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
| `Srs5g.Sia` | `https://api-sia.ut.ac.id/global-rest/api/internal` |

Override with `config :srs5g, base_url: ..., kelulusan_url: ..., sia_url: ...`
or with the matching options to `Srs5g.Client.new/1`.

## Operations

Main GraphQL:

- `upbjj/1`
- `program_studi/1`
- `waktu_validasi/1`
- `waktu_validasi_sanggah_rpl/1`
- `laporan_ajuan_sanggah/2`
- `ajuan_sanggah/1`
- `data_pribadi_valid/2`
- `search_data_validasi/2`
- `peragaan_dp_by_params/2`
- `all_bill_mhs/2`

Kelulusan GraphQL:

- `log_gagal_entry_yudisium/2`
- `data_entry_yudisium/2`
- `check_data_penjaringan_1on1/3`
- `data_drop_mata_kuliah/2`
- `info_entry_yudisium/2`
- `update_ipk_1_1/2`

api-sia downloads, returning `{:ok, binary}`:

- `Srs5g.Sia.transkrip_sementara/3`
- `Srs5g.Sia.get_berkas/3`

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