sub init()
    m.status = m.top.findNode("status")
    m.movieInfo = m.top.findNode("movieInfo")
    m.sourceInfo = m.top.findNode("sourceInfo")
    m.browseButton = m.top.findNode("browseButton")
    m.browseButton.observeField("buttonSelected", "onBrowseSelected")
    m.top.setFocus(true)
end sub

sub onBrowseSelected()
    movie = {
        id: "demo-001"
        title: "Película de demostración"
        year: 2026
    }

    m.movieInfo.text = movie.title + " (" + movie.year.ToStr() + ")"

    providers = GetAuthorizedProviders()
    if providers.Count() = 0 then
        m.status.text = "No hay proveedores autorizados configurados."
        m.sourceInfo.text = "El flujo está preparado; falta conectar una API o proveedor con permiso de uso."
        return
    end if

    m.status.text = "Consultando proveedores..."
    results = FindMovieSources(movie, providers)
    m.sourceInfo.text = results.Count().ToStr() + " fuentes válidas encontradas."
end sub
