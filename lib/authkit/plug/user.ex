defmodule AuthKit.Plug.User do
  import Plug.Conn

  def init(default), do: default

  def call(conn, opts) do
    fallback = Keyword.get(opts, :fallback)

    case AuthKit.Plug.Session.get_assign(conn, :user) do
      nil ->
        conn |> fallback.() |> halt()

      _user ->
        conn
    end
  end
end
