defmodule AuthKit.Plug.Session do
  require Logger
  import Plug.Conn

  def init(default), do: default

  def call(conn, _default) do
    case get_session_from_cookie(conn) do
      nil ->
        conn
        |> delete_session(:user)
        |> delete_session(:token)

      token ->
        case AuthKit.SessionStorage.validate(token) do
          {:error, _} ->
            conn
            |> delete_session(:user)
            |> delete_session(:token)

          {:ok, user} ->
            conn
            |> put_session(:user, user)
            |> put_session(:token, token)
            |> assign(:user, user)
        end
    end
  end

  defp get_session_from_cookie(conn) do
    conn
    |> fetch_cookies()
    |> Map.get(:cookies)
    |> Map.get("session")
  end

  def get_assign(conn, key) do
    try do
      conn.assigns[key]
    rescue
      KeyError -> nil
    end
  end
end
