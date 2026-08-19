defmodule AuthKit.Schema.Session do
  defmacro __using__(opts) do
    repo = Keyword.fetch!(opts, :repo)
    session_schema = Keyword.fetch!(opts, :session_schema)

    quote location: :keep do
      use Ecto.Schema
      import Ecto.Changeset
      import Ecto.Query

      @repo unquote(repo)
      @session_schema unquote(session_schema)
      @default_age 24 * 3600

      schema "sessions" do
        field(:user_id, :integer)
        field(:token, :string)
        field(:exp_at, :utc_datetime)

        timestamps()
      end

      def default_age(), do: @default_age

      def changeset(user, attrs) do
        user
        |> cast(attrs, [:user_id, :token])
        |> validate_required([:user_id, :token])
        |> unique_constraint([:token],
          name: :session_token_index,
          message: "already exists"
        )
        |> put_exp_at()
      end

      defp put_exp_at(changeset) do
        case changeset do
          %Ecto.Changeset{valid?: true} ->
            exp_at =
              DateTime.utc_now(:second)
              |> DateTime.add(@default_age)
              |> DateTime.truncate(:second)

            put_change(changeset, :exp_at, exp_at)

          _ ->
            changeset
        end
      end

      def gen_token(), do: :crypto.strong_rand_bytes(42) |> Base.url_encode64()

      def get_by_user_id(user_id) when is_number(user_id) do
        @repo.all(
          from(s in @session_schema,
            where: s.user_id == ^user_id,
            order_by: [desc: s.exp_at]
          )
        )
      end
    end
  end
end
