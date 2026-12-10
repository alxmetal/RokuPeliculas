' Registro central de proveedores autorizados.
' Añade aquí únicamente servicios propios o proveedores cuya API tengas permiso para utilizar.

function GetAuthorizedProviders() as Object
    return []
end function

function FindMovieSources(movie as Object, providers as Object) as Object
    results = []

    if movie = invalid or providers = invalid then return results

    for each provider in providers
        if provider <> invalid and provider.DoesExist("searchMovie")
            providerResults = provider.searchMovie(movie)
            if providerResults <> invalid then
                for each item in providerResults
                    normalized = NormalizeSourceResult(item, provider)
                    if normalized <> invalid then results.Push(normalized)
                end for
            end if
        end if
    end for

    return results
end function

function NormalizeSourceResult(item as Object, provider as Object) as Object
    if item = invalid then return invalid
    if not item.DoesExist("url") then return invalid
    if item.url = invalid or item.url = "" then return invalid

    result = {
        providerName: "Proveedor"
        quality: "Desconocida"
        language: "No especificado"
        streamFormat: "Desconocido"
        url: item.url
        isAvailable: true
    }

    if provider <> invalid and provider.DoesExist("name")
        result.providerName = provider.name
    end if
    if item.DoesExist("quality") and item.quality <> invalid
        result.quality = item.quality
    end if
    if item.DoesExist("language") and item.language <> invalid
        result.language = item.language
    end if
    if item.DoesExist("streamFormat") and item.streamFormat <> invalid
        result.streamFormat = item.streamFormat
    end if
    if item.DoesExist("isAvailable")
        result.isAvailable = item.isAvailable
    end if

    return result
end function
