import Config

if File.exists?(".env") do
  File.stream!(".env")
  |> Enum.filter(&(String.contains?(&1, "=") and not String.starts_with?(&1, "#")))
  |> Enum.each(fn line ->
    [key, value] = String.split(line, "=", parts: 2)
    System.put_env(String.trim(key), String.trim(value))
  end)
end

config :nostrum,
  token: System.get_env("BOT_TOKEN"),
  gateway_intents: [
    :message_content,
    :guild_messages,
    :direct_messages
  ]
