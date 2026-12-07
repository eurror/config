return {
  on_attach = function(client)
    -- Hover comes from ty.
    client.server_capabilities.hoverProvider = false
  end,
}
