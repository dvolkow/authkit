defmodule AuthKit.Schema.User do
  defmacro __using__(_opts) do
    quote location: :keep do
      use Ecto.Schema
      import Ecto.Changeset

      schema "users" do
        field(:login, :string)
        field(:password, :string, virtual: true)
        field(:password_hash, :string)
        field(:role, :string, default: "user")
        field(:is_active, :boolean, default: true)

        timestamps()
      end

      def changeset(user, attrs) do
        user
        |> cast(attrs, [:login, :password, :role, :is_active])
        |> validate_required([:login, :password])
        |> unique_constraint([:login],
          name: :users_login_index,
          message: "login already exists"
        )
        |> put_password_hash()
      end

      defp put_password_hash(changeset) do
        case changeset do
          %Ecto.Changeset{valid?: true, changes: %{password: pass}} ->
            put_change(changeset, :password_hash, Bcrypt.hash_pwd_salt(pass))

          _ ->
            changeset
        end
      end

      def verify_password(user, password) do
        Bcrypt.verify_pass(password, user.password_hash)
      end
    end
  end
end
