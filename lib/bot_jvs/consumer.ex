defmodule BotJVS.Consumer do
  use Nostrum.Consumer

  def handle_event({:MESSAGE_CREATE, %{author: %{bot: true}}, _ws_state}), do: :ignore

  def handle_event({:MESSAGE_CREATE, %{content: "!ping"} = msg, _ws_state}), do: BotJVS.Commands.ping(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!lembretes"} = msg, _ws_state}), do: BotJVS.Commands.lembretes(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!comandos"} = msg, _ws_state}), do: BotJVS.Commands.ajuda(msg)

  def handle_event({:MESSAGE_CREATE, %{content: "!cep " <> _} = msg, _ws_state}), do: BotJVS.Commands.cep(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!converter " <> _} = msg, _ws_state}), do: BotJVS.Commands.converter(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!lembrar " <> _} = msg, _ws_state}), do: BotJVS.Commands.lembrar(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!perfil " <> _} = msg, _ws_state}), do: BotJVS.Commands.perfil(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!github " <> _} = msg, _ws_state}), do: BotJVS.Commands.github(msg)

  def handle_event({:MESSAGE_CREATE, %{content: "!sorteio " <> _} = msg, _ws_state}), do: BotJVS.Commands.sorteio(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!calc " <> _} = msg, _ws_state}), do: BotJVS.Commands.calc(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!traduzir " <> _} = msg, _ws_state}), do: BotJVS.Commands.traduzir(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!piada"} = msg, _ws_state}), do: BotJVS.Commands.piada(msg)
  def handle_event({:MESSAGE_CREATE, %{content: "!conselho"} = msg, _ws_state}), do: BotJVS.Commands.conselho(msg)

  def handle_event(_event), do: :ignore
end
