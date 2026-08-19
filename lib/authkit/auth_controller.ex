defmodule AuthKit.AuthController do
  defmacro __using__(opts) do
    app_name = Keyword.fetch!(opts, :app)
    auth_mod = Keyword.fetch!(opts, :auth)
    max_age = Keyword.fetch!(opts, :max_age)
    redirect_to = Keyword.fetch!(opts, :redirect_to)
    fallback = Keyword.fetch!(opts, :fallback)

    quote location: :keep do
      use unquote(app_name), :controller

      @auth_mod unquote(auth_mod)
      @max_age unquote(max_age)
      @redirect_to unquote(redirect_to)

      # POST /login
      def login(conn, %{"login" => login, "password" => password}) do
        with {:ok, user} <- @auth_mod.authenticate(login, password),
             {:ok, token} <- @auth_mod.start_session(user) do
          conn
          |> put_resp_cookie("session", token,
            max_age: @max_age,
            http_only: true,
            secure: true,
            same_site: "Strict"
          )
          |> redirect(to: @redirect_to)
        else
          _ ->
            conn
            |> unquote(fallback).()
        end
      end
    end
  end
end
