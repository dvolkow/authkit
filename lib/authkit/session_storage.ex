defmodule AuthKit.SessionStorage do
  @ets_table :sessions
  @default_age 24 * 3600
  require Logger
  use GenServer

  def start_link(init_state) do
    GenServer.start_link(__MODULE__, init_state, name: __MODULE__)
  end

  @impl true
  def init(_state) do
    Logger.debug("#{__MODULE__} starting...")
    :ets.new(@ets_table, [:named_table, :set, :public, read_concurrency: true])

    # recovery from dump
    :dets.open_file(@ets_table, type: :set)
    :ets.from_dets(@ets_table, @ets_table)
    :dets.close(@ets_table)

    {:ok, []}
  end

  def put(nil, _user), do: :error

  def put(token, user) do
    case :ets.lookup(@ets_table, token) do
      [] ->
        exp_at =
          DateTime.utc_now(:second)
          |> DateTime.add(@default_age)
          |> DateTime.truncate(:second)

        :ets.insert(@ets_table, {token, {exp_at, user}})
        to_dets()
        :ok

      _ ->
        :error
    end
  end

  def update(nil, _user), do: :error

  def update(token, new_user) do
    case :ets.lookup(@ets_table, token) do
      [] ->
        exp_at =
          DateTime.utc_now(:second)
          |> DateTime.add(@default_age)
          |> DateTime.truncate(:second)

        :ets.insert(@ets_table, {token, {exp_at, new_user}})
        to_dets()
        :ok

      [{^token, {exp_at, _}}] ->
        :ets.insert(@ets_table, {token, {exp_at, new_user}})
        to_dets()
        :ok
    end
  end

  def revoke(token) do
    :ets.delete(@ets_table, token)
    to_dets()
  end

  def update_all_sessions(user) do
    user.id
    |> find_sessions()
    |> Enum.each(fn {token, timestamp, _} ->
      :ets.insert(@ets_table, {token, {timestamp, user}})
    end)

    to_dets()
    user
  end

  def find_sessions(), do: :ets.tab2list(@ets_table)

  def find_sessions(user_id) do
    filter_fn = fn {key, {timestamp, user}}, acc ->
      case user do
        %{id: ^user_id} -> [{key, timestamp, user} | acc]
        _ -> acc
      end
    end

    # Запускаем обход таблицы
    :ets.foldl(filter_fn, [], @ets_table)
  end

  def delete_user(user_id) do
    user_id
    |> find_sessions()
    |> Enum.each(fn {token, _, _} ->
      revoke(token)
    end)
  end

  def validate(token) do
    case :ets.lookup(@ets_table, token) do
      [] ->
        {:error, :invalid_session}

      [{^token, {exp_at, user}}] ->
        now = DateTime.utc_now(:second)

        cond do
          DateTime.diff(now, exp_at) > 0 ->
            {:error, :expired_session}

          true ->
            {:ok, user}
        end
    end
  end

  @impl true
  def terminate(_reason, _state) do
    Logger.debug("dump #{@ets_table} to dets...")
    to_dets()
    Logger.debug("success for dump #{@ets_table}")
    :ok
  end

  defp to_dets() do
    :dets.open_file(@ets_table, type: :set)
    :ets.to_dets(@ets_table, @ets_table)
    :dets.close(@ets_table)
  end
end
