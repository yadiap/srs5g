# SRS5G SSO Login — Design

## Intent

`srs5g` currently logs in with email + password (`Srs5g.login/3` → `loginUser`).
SRS5G also accepts a Microsoft (My UT / `@ecampus.ut.ac.id`) token through
`mutation { loginSso }`. Add a headless Elixir path for that, so a script or
service can log in without a browser password.

## Why

The web app uses MSAL in the browser, so the password never touches a backend.
A server-side client cannot do that. The only flow that works without UT IT
changing the app registration is the OAuth 2.0 **device code** flow, which the
public client `672c6df9-86ef-4a17-8d65-2eb769e82de9` already accepts (verified
against `login.microsoftonline.com/common`).

## Goals

- `Srs5g.login_sso/1` returns the same `%Srs5g.Client{token: ...}` as `login/3`,
  where the token is the SRS session token from `loginSso`.
- Show the user the device code (callback or default console print).
- Map Microsoft OAuth errors to `%Srs5g.Error{}`.

## Non-goals

- No browser redirect flow, no loopback redirect URI, no local web server.
- No token refresh or storage. Call again to log in again, same as `login/3`.
- No new dependencies.
- No re-implementation of `mySession` or user lookup.

## Constraints

- Public client, no secret. PKCE does not apply to device code.
- The client ID, authority, and scope belong to UT. Copy them verbatim from the
  web bundle; do not invent values.
- UT can disable device code on that app registration at any time. Document it.
- No real credentials, tokens, or device codes in the repo or fixtures.

## Approaches considered

| Approach | Needs | Outcome |
|---|---|---|
| Device code flow with UT's public client | nothing new | **chosen** |
| Auth code + PKCE with `http://localhost` redirect | UT must register the redirect URI | blocked |
| Own app registration | UT IT creates app and grants `access_as_user` | correct long term, blocked now |

## The how (decided)

- New module `Srs5g.Sso`: `start_device_flow/1` and `wait_for_token/2`.
- `Srs5g.login_sso/1` composes: device flow → notify → poll → `loginSso`.
- Defaults from application config, overridable per call:
  - `:sso_client_id` = `672c6df9-86ef-4a17-8d65-2eb769e82de9`
  - `:sso_authority` = `https://login.microsoftonline.com/common`
  - `:sso_scope` = `api://76107c8b-d45c-4cf9-a843-1d3e9031e5f6/access_as_user openid profile offline_access`
- Test-only overrides `:device_code_url` and `:token_url`, plus `:sleep`
  (a `fun/1`) so polling tests do not wait.
- Default prompt prints the `verification_uri` and `user_code` with `IO.puts/1`.
  `:on_prompt` accepts a `fun/1` for other UIs.

## Left to the builder

Exact wording of the printed prompt and the error message format. Nothing else.
