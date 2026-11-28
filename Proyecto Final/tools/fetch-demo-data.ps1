$ErrorActionPreference = 'Stop'
$sites = @(
    [ordered]@{ id = 'jutiapa'; nombre = 'Jutiapa'; pais = 'Guatemala'; lat = 14.291; lon = -89.895 },
    [ordered]@{ id = 'cordoba'; nombre = 'Cordoba'; pais = 'Espana'; lat = 37.888; lon = -4.779 },
    [ordered]@{ id = 'oaxaca'; nombre = 'Oaxaca de Juarez'; pais = 'Mexico'; lat = 17.073; lon = -96.726 },
    [ordered]@{ id = 'nairobi'; nombre = 'Nairobi'; pais = 'Kenia'; lat = -1.286; lon = 36.817 },
    [ordered]@{ id = 'iowa'; nombre = 'Ames, Iowa'; pais = 'United States'; lat = 42.034; lon = -93.620 },
    [ordered]@{ id = 'sao-paulo'; nombre = 'Sao Paulo'; pais = 'Brazil'; lat = -23.551; lon = -46.633 }
)
$endDate = (Get-Date).AddDays(-7).ToString('yyyy-MM-dd')
$startDate = (Get-Date $endDate).AddDays(-364).ToString('yyyy-MM-dd')
$speciesName = 'Plumeria rubra'
$match = Invoke-RestMethod -Uri 'https://api.gbif.org/v1/species/match?name=Plumeria%20rubra' -TimeoutSec 30
$taxonKey = $match.usageKey
$results = @()

foreach ($site in $sites) {
    Write-Host "Consultando $($site.nombre), $($site.pais)..."
    $forecast = $null
    $history = $null
    $soilResponse = $null
    $occurrenceResponse = $null
    $errors = @()

    try {
        $forecastUrl = "https://api.open-meteo.com/v1/forecast?latitude=$($site.lat)&longitude=$($site.lon)&current=temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m&daily=temperature_2m_mean,precipitation_sum,shortwave_radiation_sum&past_days=7&forecast_days=1&timezone=auto"
        $forecast = Invoke-RestMethod -Uri $forecastUrl -TimeoutSec 40
    } catch { $errors += "Open-Meteo actual: $($_.Exception.Message)" }

    try {
        $historyUrl = "https://archive-api.open-meteo.com/v1/archive?latitude=$($site.lat)&longitude=$($site.lon)&start_date=$startDate&end_date=$endDate&daily=temperature_2m_mean,precipitation_sum,shortwave_radiation_sum&timezone=auto"
        $history = Invoke-RestMethod -Uri $historyUrl -TimeoutSec 60
    } catch { $errors += "Open-Meteo historico: $($_.Exception.Message)" }

    try {
        $soilUrl = "https://rest.isric.org/soilgrids/v2.0/properties/query?lon=$($site.lon)&lat=$($site.lat)&property=clay&property=sand&property=soc&property=phh2o&depth=0-5cm&value=mean"
        $soilResponse = Invoke-RestMethod -Uri $soilUrl -TimeoutSec 60
    } catch { $errors += "SoilGrids: $($_.Exception.Message)" }

    try {
        $delta = 0.5
        $latMin = [math]::Max(-90, $site.lat - $delta)
        $latMax = [math]::Min(90, $site.lat + $delta)
        $lonMin = [math]::Max(-180, $site.lon - $delta)
        $lonMax = [math]::Min(180, $site.lon + $delta)
        $occUrl = "https://api.gbif.org/v1/occurrence/search?taxonKey=$taxonKey&decimalLatitude=$latMin,$latMax&decimalLongitude=$lonMin,$lonMax&hasCoordinate=true&limit=100&offset=0"
        $occurrenceResponse = Invoke-RestMethod -Uri $occUrl -TimeoutSec 60
    } catch { $errors += "GBIF: $($_.Exception.Message)" }

    $climate = [ordered]@{
        fuente = 'Open-Meteo Historical Weather API'
        periodo = [ordered]@{ inicio = $startDate; fin = $endDate }
        temperatura_media_c = $null
        precipitacion_total_mm = $null
        radiacion_media_mj_m2_dia = $null
        dias = 0
    }
    if ($history -and $history.daily) {
        $temps = @($history.daily.temperature_2m_mean | Where-Object { $null -ne $_ })
        $rain = @($history.daily.precipitation_sum | Where-Object { $null -ne $_ })
        $radiation = @($history.daily.shortwave_radiation_sum | Where-Object { $null -ne $_ })
        if ($temps.Count) { $climate.temperatura_media_c = [math]::Round(($temps | Measure-Object -Average).Average, 2) }
        if ($rain.Count) { $climate.precipitacion_total_mm = [math]::Round(($rain | Measure-Object -Sum).Sum, 1) }
        if ($radiation.Count) { $climate.radiacion_media_mj_m2_dia = [math]::Round(($radiation | Measure-Object -Average).Average, 2) }
        $climate.dias = @($history.daily.time).Count
    }

    $soil = [ordered]@{
        coordenadas = [ordered]@{ lat = $site.lat; lon = $site.lon }
        fuente = 'ISRIC SoilGrids v2.0'
        profundidad = '0-5 cm'
        propiedades = [ordered]@{}
        atribucion = 'ISRIC SoilGrids'
    }
    if ($soilResponse -and $soilResponse.properties.layers) {
        foreach ($layer in $soilResponse.properties.layers) {
            $soil.propiedades[$layer.name] = [ordered]@{
                valor = $layer.depths[0].values.mean
                unidad = $layer.unit_measure.mapped_units
            }
        }
    }

    $points = @()
    $totalOccurrences = 0
    if ($occurrenceResponse) {
        $totalOccurrences = [int]$occurrenceResponse.count
        foreach ($record in $occurrenceResponse.results) {
            if ($null -ne $record.decimalLatitude -and $null -ne $record.decimalLongitude) {
                $points += [ordered]@{
                    lat = [double]$record.decimalLatitude
                    lon = [double]$record.decimalLongitude
                    fecha = $record.eventDate
                    pais = $record.country
                }
            }
        }
    }

    $weather = [ordered]@{ actual = $null; fuente = 'Open-Meteo Forecast API' }
    if ($forecast -and $forecast.current) {
        $weather.actual = [ordered]@{
            temperatura_c = $forecast.current.temperature_2m
            humedad_relativa_pct = $forecast.current.relative_humidity_2m
            precipitacion_mm = $forecast.current.precipitation
            viento_kmh = $forecast.current.wind_speed_10m
            hora = $forecast.current.time
        }
    }

    $results += [ordered]@{
        id = $site.id
        nombre = $site.nombre
        pais = $site.pais
        lat = $site.lat
        lon = $site.lon
        especie = $speciesName
        weather = $weather
        clima = $climate
        nasa = $null
        suelo = $soil
        ocurrencias = [ordered]@{
            fuente = 'GBIF Occurrence API'
            nombre_consultado = $speciesName
            nombre_aceptado = $match.scientificName
            taxonKey = $taxonKey
            radio_grados = 0.5
            total = $totalOccurrences
            puntos = $points
            limite_mostrado = 100
        }
        lugar = [ordered]@{
            nombre = $site.nombre
            pais = $site.pais
            display_name = "$($site.nombre), $($site.pais)"
            atribucion = 'Ubicacion de referencia; coordenadas consultadas en las fuentes indicadas.'
        }
        errores_al_generar = $errors
    }
}

$species = @(
    [ordered]@{ id = 5; nombre_comun = 'Plumeria'; nombre_cientifico = 'Plumeria rubra'; tipo = 'arborea'; temp_optima = 27; temp_min = 15; temp_max = 38; luz_optima = 1000; luz_min = 300; luz_max = 2200; agua_optima = 40; agua_min = 20; agua_max = 60; nutrientes_opt = 60; co2_optimo = 400; tasa_r = 0.12; capacidad_k = 150; dias_madurez = 120; biomasa_max = 1200; color_tallo = '#365e38'; color_hoja = '#88d424'; color_flor = '#fffcf7'; descripcion = 'Arbol tropical ornamental con flores fragantes de 5 petalos. Especie nativa mesoamericana.' },
    [ordered]@{ id = 1; nombre_comun = 'Maiz'; nombre_cientifico = 'Zea mays'; tipo = 'herbacea'; temp_optima = 28; temp_min = 10; temp_max = 40; luz_optima = 1000; luz_min = 300; luz_max = 2200; agua_optima = 55; agua_min = 30; agua_max = 75; nutrientes_opt = 75; co2_optimo = 400; tasa_r = 0.18; capacidad_k = 120; dias_madurez = 120; biomasa_max = 800; color_tallo = '#3d6b28'; color_hoja = '#5cb31a'; color_flor = '#f5e642'; descripcion = 'Cereal de alto rendimiento originario de Mesoamerica.' },
    [ordered]@{ id = 2; nombre_comun = 'Frijol'; nombre_cientifico = 'Phaseolus vulgaris'; tipo = 'herbacea'; temp_optima = 24; temp_min = 12; temp_max = 35; luz_optima = 700; luz_min = 200; luz_max = 1800; agua_optima = 50; agua_min = 35; agua_max = 70; nutrientes_opt = 65; co2_optimo = 380; tasa_r = 0.14; capacidad_k = 80; dias_madurez = 85; biomasa_max = 350; color_tallo = '#2d5a1e'; color_hoja = '#3d8b2f'; color_flor = '#ffffff'; descripcion = 'Leguminosa con fijacion biologica de nitrogeno en el suelo.' },
    [ordered]@{ id = 3; nombre_comun = 'Tomate'; nombre_cientifico = 'Solanum lycopersicum'; tipo = 'herbacea'; temp_optima = 26; temp_min = 13; temp_max = 38; luz_optima = 850; luz_min = 250; luz_max = 2000; agua_optima = 60; agua_min = 40; agua_max = 80; nutrientes_opt = 70; co2_optimo = 400; tasa_r = 0.16; capacidad_k = 110; dias_madurez = 100; biomasa_max = 600; color_tallo = '#2e6b18'; color_hoja = '#4caf50'; color_flor = '#ffd700'; descripcion = 'Hortaliza de fruto rojo ampliamente cultivada.' },
    [ordered]@{ id = 4; nombre_comun = 'Arabidopsis'; nombre_cientifico = 'Arabidopsis thaliana'; tipo = 'herbacea'; temp_optima = 22; temp_min = 8; temp_max = 30; luz_optima = 500; luz_min = 100; luz_max = 1200; agua_optima = 45; agua_min = 25; agua_max = 65; nutrientes_opt = 60; co2_optimo = 400; tasa_r = 0.20; capacidad_k = 30; dias_madurez = 45; biomasa_max = 50; color_tallo = '#3a7a3a'; color_hoja = '#7cc87c'; color_flor = '#eeeeee'; descripcion = 'Planta modelo con genoma completamente mapeado.' }
)

$demo = [ordered]@{
    schema_version = 1
    generado_en = (Get-Date).ToUniversalTime().ToString('o')
    aviso = 'Datos precargados de referencia para el modo demo; son instantaneas y no sustituyen consultas en vivo ni mediciones de parcela.'
    fuentes = @('Open-Meteo Forecast API', 'Open-Meteo Historical Weather API', 'ISRIC SoilGrids v2.0', 'GBIF Species API', 'GBIF Occurrence API')
    especies = $species
    ubicaciones = $results
}

$demo | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath public\data\demo.json -Encoding utf8
Write-Host "Modo demo guardado en public/data/demo.json con $($results.Count) ubicaciones."
