function JShop.notify(source, arg1, arg2, arg3)
    if source == 0 then
        local msg = arg3 and (tostring(arg1) .. ': ' .. tostring(arg2)) or (arg2 and tostring(arg2) or tostring(arg1))
        print(('[JShopBridge] %s'):format(tostring(msg or '')))
        return
    end
    if not source then return end
    TriggerClientEvent('JShopBridge:notify', source, arg1, arg2, arg3)
end

JShop.Notify = JShop.notify
JShop.showNotification = JShop.notify