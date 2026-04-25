local SecretManager = {}

function SecretManager:Init()
	-- Server-only secret logic; never expose secret conditions to the client.
	print("[SecretManager] Init")
end

return SecretManager

