defmodule Srs5g.Sia do
  @moduledoc """
  Downloads from the api-sia host. Both endpoints return file bodies.
  """

  alias Srs5g.{Client, Error}

  @id_format ~r/^[A-Za-z0-9_-]+$/

  @spec transkrip_sementara(Client.t(), String.t(), String.t()) ::
          {:ok, binary()} | {:error, Error.t()}
  def transkrip_sementara(client, nim, type \\ "rpl") do
    url = client.sia_url <> "/cetak-transkip-sementara"
    download(client, url, params: [nim: nim, type: type])
  end

  @spec get_berkas(Client.t(), String.t(), String.t()) :: {:ok, binary()} | {:error, Error.t()}
  def get_berkas(client, transkrip_id, jenis_id) do
    with :ok <- validate_id(transkrip_id),
         :ok <- validate_id(jenis_id) do
      url =
        client.sia_url <>
          "/get-berkas-admisi/transkrip/#{transkrip_id}/#{jenis_id}"

      download(client, url, [])
    end
  end

  defp validate_id(id) do
    if is_binary(id) and Regex.match?(@id_format, id) do
      :ok
    else
      {:error, Error.new("invalid id")}
    end
  end

  defp download(client, url, opts) do
    case Client.get(client, url, opts) do
      {:ok, %Req.Response{body: body}} when is_binary(body) -> {:ok, body}
      {:ok, %Req.Response{}} -> {:error, Error.new("unexpected download response")}
      {:error, error} -> {:error, error}
    end
  end
end
