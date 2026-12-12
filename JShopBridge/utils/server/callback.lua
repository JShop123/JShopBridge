function JShop.registerCallback(name, fn)
    lib.callback.register(name, function(source, ...)
        local results = nil
        local cb = function(...)
            results = { ... }
        end
        local ok, ret = pcall(function(...)
            return table.pack(fn(source, cb, ...))
        end, ...)
        if not ok then
            error(ret)
        end
        if results then
            return table.unpack(results)
        end
        if ret and ret.n then
            return table.unpack(ret, 1, ret.n)
        end
    end)
end

function JShop.clientCallback(name, source, cb, ...)
    lib.callback(name, source, cb, ...)
end

function JShop.awaitClientCallback(name, source, ...)
    return lib.callback.await(name, source, ...)
end