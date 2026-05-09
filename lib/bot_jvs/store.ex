defmodule BotJVS.Store do
  use GenServer

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{lembretes: %{}, perfil_historico: %{}}, name: __MODULE__)
  end

  def init(state) do
    new_state = case File.read("data.json") do
      {:ok, contents} ->
        case Jason.decode(contents) do
          {:ok, decoded} ->
            %{
              lembretes: Map.get(decoded, "lembretes", %{}),
              perfil_historico: Map.get(decoded, "perfil_historico", %{})
            }
          _ -> state
        end
      {:error, _} -> state
    end
    {:ok, new_state}
  end

  def add_lembrete(user_id, texto) do
    GenServer.cast(__MODULE__, {:add_lembrete, to_string(user_id), texto})
  end

  def get_lembretes(user_id) do
    GenServer.call(__MODULE__, {:get_lembretes, to_string(user_id)})
  end

  def add_historico_perfil(user_id, perfil) do
    GenServer.cast(__MODULE__, {:add_historico, to_string(user_id), perfil})
  end

  def handle_cast({:add_lembrete, user_id, texto}, state) do
    current = Map.get(state.lembretes, user_id, [])
    new_lembretes = Map.put(state.lembretes, user_id, [texto | current])
    new_state = %{state | lembretes: new_lembretes}
    save_to_file(new_state)
    {:noreply, new_state}
  end

  def handle_cast({:add_historico, user_id, perfil}, state) do
    current = Map.get(state.perfil_historico, user_id, [])
    new_list = Enum.take([perfil | current], 10)
    new_hist = Map.put(state.perfil_historico, user_id, new_list)
    new_state = %{state | perfil_historico: new_hist}
    save_to_file(new_state)
    {:noreply, new_state}
  end

  def handle_call({:get_lembretes, user_id}, _from, state) do
    {:reply, Map.get(state.lembretes, user_id, []), state}
  end

  defp save_to_file(state) do
    File.write("data.json", Jason.encode!(state))
  end
end
