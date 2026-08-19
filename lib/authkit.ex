# lib/auth_kit.ex
defmodule AuthKit do
  @moduledoc """
  Конфигурируемая библиотека авторизации.
  """

  defmacro __using__(opts) do
    repo = Keyword.fetch!(opts, :repo)
    user_schema = Keyword.fetch!(opts, :user_schema)
    session_schema = Keyword.fetch!(opts, :session_schema)

    quote location: :keep do
      @repo unquote(repo)
      @user_schema unquote(user_schema)
      @session_schema unquote(session_schema)

      require Logger

      def register_user(attrs) do
        %@user_schema{}
        |> @user_schema.changeset(attrs)
        |> @repo.insert()
      end

      def authenticate(login, password) do
        with user when not is_nil(user) <- @repo.get_by(@user_schema, login: login),
             true <- @user_schema.verify_password(user, password) do
          {:ok, user}
        else
          _ -> {:error, :invalid_credentials}
        end
      end

      def start_session(user) do
        token = @session_schema.gen_token()

        with {:ok, _session} <-
               %@session_schema{}
               |> @session_schema.changeset(%{
                 "token" => token,
                 "user_id" => user.id
               })
               |> @repo.insert(),
             :ok <- AuthKit.SessionStorage.put(token, user) do
          {:ok, token}
        else
          _ -> {:error, :session_start_failed}
        end
      end

      def validate_session(token) do
        case @repo.get_by(@session_schema, token: token) do
          nil ->
            Logger.error("invalid_session")
            {:error, :invalid_session}

          session ->
            now = DateTime.utc_now(:second)

            cond do
              DateTime.diff(now, session.exp_at) > 0 ->
                {:error, :expired_session}

              true ->
                {:ok, session.user_id}
            end
        end
      end

      def fetch_user_id(nil), do: nil

      def fetch_user_id(token) do
        case @repo.get_by(@session_schema, token: token) do
          nil -> nil
          session_data -> session_data.user_id
        end
      end

      def get_user(id), do: @repo.get(@user_schema, id)
    end
  end
end
