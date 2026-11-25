defmodule Srs5g.Error do
  @moduledoc """
  Error returned by SRS5G operations.
  """

  defexception [:message, :status, :errors]

  @type t :: %__MODULE__{
          message: String.t(),
          status: integer() | nil,
          errors: list() | nil
        }

  @doc """
  Builds an error from a message, an exception, or a list of GraphQL errors.

  A list is joined into `:message` by `"message"` values and kept in `:errors`.
  """
  @spec new(String.t() | Exception.t() | list()) :: t()
  def new(message) when is_binary(message), do: %__MODULE__{message: message}

  def new(%{__exception__: true} = exception),
    do: %__MODULE__{message: Exception.message(exception)}

  def new(errors) when is_list(errors) do
    %__MODULE__{message: join_messages(errors), errors: errors}
  end

  @doc """
  Builds an error from a non-2xx HTTP response.

  The message is `"HTTP <status>"`, plus GraphQL error messages when the body
  has an `errors` list. The full body is not included, to avoid leaking student
  data.
  """
  @spec from_response(integer(), term()) :: t()
  def from_response(status, body) do
    messages = error_messages(body)
    message = if messages == "", do: "HTTP #{status}", else: "HTTP #{status}: #{messages}"

    %__MODULE__{message: message, status: status, errors: errors(body)}
  end

  defp error_messages(%{"errors" => errors}) when is_list(errors), do: join_messages(errors)
  defp error_messages(_body), do: ""

  defp errors(%{"errors" => errors}) when is_list(errors), do: errors
  defp errors(_body), do: nil

  defp join_messages(errors) do
    errors
    |> Enum.map(&error_message/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join("; ")
  end

  defp error_message(%{"message" => message}), do: to_string(message)
  defp error_message(%{message: message}), do: to_string(message)
  defp error_message(message) when is_binary(message), do: message
  defp error_message(_error), do: ""
end
