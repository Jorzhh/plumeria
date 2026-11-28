import demoData from '../data/demo.json';

const API_BASE = (
    import.meta.env.VITE_API_BASE ||
    (import.meta.env.DEV ? 'http://127.0.0.1:8086/api' : '')
).replace(/\/$/, '');
const API_ORIGIN = API_BASE.replace(/\/api$/i, '');
const DEMO_STORAGE = {
    simulations: 'biolab-demo-simulations',
    measurements: 'biolab-demo-measurements',
    decisions: 'biolab-demo-decisions'
};

let demoMode = false;
let healthPromise;

function updateMode(isDemo, reason = '') {
    demoMode = isDemo;
    document.body?.classList.toggle('demo-mode', isDemo);

    const status = document.getElementById('api-status-text');
    if (status) {
        status.textContent = isDemo ? 'Modo demo · datos precargados' : 'Backend HTTPS conectado';
        status.style.color = isDemo ? '#ffca65' : '#a8f060';
        if (reason) status.title = reason;
    }

    const banner = document.getElementById('demo-mode-banner');
    if (banner) {
        banner.hidden = !isDemo;
        if (isDemo) {
            const snapshotDate = new Date(demoData.generado_en).toLocaleDateString('es-MX');
            banner.textContent = `Modo demo: instantánea del ${snapshotDate}. Si el backend no responde, la simulación se guarda en este navegador.`;
        }
    }
    window.dispatchEvent(new CustomEvent('biolab:mode', { detail: { demo: isDemo, reason } }));
}

async function checkBackend() {
    if (!API_ORIGIN) {
        updateMode(true, 'No se configuró VITE_API_BASE.');
        return false;
    }

    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 4000);

    try {
        const response = await fetch(`${API_ORIGIN}/health`, {
            method: 'GET',
            headers: { Accept: 'application/json' },
            signal: controller.signal,
            cache: 'no-store'
        });

        if (!response.ok) throw new Error(`Health HTTP ${response.status}`);
        updateMode(false);
        return true;
    } catch (error) {
        updateMode(true, error.name === 'AbortError' ? 'El servidor tardó más de 4 segundos.' : error.message);
        return false;
    } finally {
        clearTimeout(timeoutId);
    }
}

healthPromise = checkBackend();

function readStore(key, initial = []) {
    try {
        return JSON.parse(localStorage.getItem(key) || JSON.stringify(initial));
    } catch {
        return initial;
    }
}

function writeStore(key, value) {
    localStorage.setItem(key, JSON.stringify(value));
}

function envelope(data) {
    return { status: 'success', data };
}

function requestBody(options) {
    try {
        return typeof options.body === 'string' ? JSON.parse(options.body) : (options.body || {});
    } catch {
        return {};
    }
}

function demoApiFetch(endpoint, options = {}) {
    const method = (options.method || 'GET').toUpperCase();
    const path = endpoint.split('?')[0];
    const body = requestBody(options);
    const species = demoData.especies || [];

    if (path === '/especies' && method === 'GET') return envelope(species);

    if (path === '/especies/' && method === 'GET') return envelope(null);
    const speciesMatch = path.match(/^\/especies\/(\d+)$/);
    if (speciesMatch && method === 'GET') {
        return envelope(species.find(item => Number(item.id) === Number(speciesMatch[1])) || null);
    }

    const simulations = readStore(DEMO_STORAGE.simulations);
    if (path === '/simulaciones' && method === 'GET') return envelope(simulations);

    if (path === '/simulaciones' && method === 'POST') {
        const nextId = simulations.reduce((max, item) => Math.max(max, Number(item.id) || 0), 0) + 1;
        const record = { ...body, id: nextId, created_at: new Date().toISOString() };
        writeStore(DEMO_STORAGE.simulations, [record, ...simulations]);
        return envelope(record);
    }

    const measurementsRoute = path.match(/^\/simulaciones\/(\d+)\/mediciones$/);
    if (measurementsRoute && method === 'GET') {
        return envelope(readStore(DEMO_STORAGE.measurements)[measurementsRoute[1]] || []);
    }

    const decisionsRoute = path.match(/^\/simulaciones\/(\d+)\/decisiones$/);
    if (decisionsRoute && method === 'GET') {
        return envelope(readStore(DEMO_STORAGE.decisions)[decisionsRoute[1]] || []);
    }

    const simulationRoute = path.match(/^\/simulaciones\/(\d+)$/);
    if (simulationRoute && method === 'GET') {
        return envelope(simulations.find(item => Number(item.id) === Number(simulationRoute[1])) || null);
    }
    if (simulationRoute && method === 'PUT') {
        const updated = simulations.map(item => Number(item.id) === Number(simulationRoute[1]) ? { ...item, ...body } : item);
        writeStore(DEMO_STORAGE.simulations, updated);
        return envelope({ message: 'Simulación guardada en este navegador.' });
    }
    if (simulationRoute && method === 'DELETE') {
        writeStore(DEMO_STORAGE.simulations, simulations.filter(item => Number(item.id) !== Number(simulationRoute[1])));
        return envelope({ message: 'Simulación eliminada de este navegador.' });
    }

    if (path === '/mediciones/batch' && method === 'POST') {
        const bySimulation = readStore(DEMO_STORAGE.measurements, {});
        for (const measurement of (body.mediciones || [])) {
            const id = String(measurement.simulacion_id);
            bySimulation[id] ||= [];
            bySimulation[id].push(measurement);
        }
        writeStore(DEMO_STORAGE.measurements, bySimulation);
        return envelope({ message: 'Mediciones guardadas en este navegador.' });
    }

    if (path === '/mediciones' && method === 'POST') {
        const bySimulation = readStore(DEMO_STORAGE.measurements, {});
        const id = String(body.simulacion_id || '0');
        bySimulation[id] ||= [];
        bySimulation[id].push(body);
        writeStore(DEMO_STORAGE.measurements, bySimulation);
        return envelope(body);
    }

    if (path === '/decisiones' && method === 'POST') {
        const bySimulation = readStore(DEMO_STORAGE.decisions, {});
        const id = String(body.simulacion_id || '0');
        bySimulation[id] ||= [];
        bySimulation[id].push(body);
        writeStore(DEMO_STORAGE.decisions, bySimulation);
        return envelope(body);
    }

    if (path === '/reportes/top-biomasa' && method === 'GET') {
        return envelope(simulations.slice().sort((a, b) => Number(b.biomasa_final || 0) - Number(a.biomasa_final || 0)).slice(0, 5));
    }
    if (path === '/reportes/eficiencia' && method === 'GET') return envelope([]);
    if (path === '/reportes/promedio-madurez' && method === 'GET') return envelope([]);
    if (path.startsWith('/reportes/comparar/') && method === 'GET') return envelope({});

    return envelope({ message: 'La acción quedó disponible solo en modo demo local.' });
}

async function apiFetch(endpoint, options = {}) {
    if (!await healthPromise) return demoApiFetch(endpoint, options);

    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 4000);

    try {
        const response = await fetch(`${API_BASE}${endpoint}`, {
            ...options,
            headers: {
                Accept: 'application/json',
                'Content-Type': 'application/json',
                ...(options.headers || {})
            },
            signal: controller.signal
        });
        const data = await response.json();
        if (!response.ok || data.status === 'error') {
            throw new Error(data.message || `HTTP ${response.status}`);
        }
        updateMode(false);
        return data;
    } catch (error) {
        updateMode(true, error.name === 'AbortError' ? 'El servidor tardó más de 4 segundos.' : error.message);
        return demoApiFetch(endpoint, options);
    } finally {
        clearTimeout(timeoutId);
    }
}

async function recheck() {
    healthPromise = checkBackend();
    return healthPromise;
}

async function getEspecies() { return (await apiFetch('/especies')).data; }
async function getEspecie(id) { return (await apiFetch(`/especies/${id}`)).data; }
async function getSimulaciones() { return (await apiFetch('/simulaciones')).data; }
async function getSimulacion(id) { return (await apiFetch(`/simulaciones/${id}`)).data; }
async function crearSimulacion(datos) { return (await apiFetch('/simulaciones', { method: 'POST', body: JSON.stringify(datos) })).data; }
async function actualizarSimulacion(id, datos) { return apiFetch(`/simulaciones/${id}`, { method: 'PUT', body: JSON.stringify(datos) }); }
async function eliminarSimulacion(id) { return apiFetch(`/simulaciones/${id}`, { method: 'DELETE' }); }
async function getMediciones(simId) { return (await apiFetch(`/simulaciones/${simId}/mediciones`)).data; }
async function guardarMedicion(datos) { return (await apiFetch('/mediciones', { method: 'POST', body: JSON.stringify(datos) })).data; }
async function guardarMedicionesBatch(mediciones) { return apiFetch('/mediciones/batch', { method: 'POST', body: JSON.stringify({ mediciones }) }); }
async function getDecisiones(simId) { return (await apiFetch(`/simulaciones/${simId}/decisiones`)).data; }
async function guardarDecision(datos) { return (await apiFetch('/decisiones', { method: 'POST', body: JSON.stringify(datos) })).data; }
async function getTopBiomasa() { return (await apiFetch('/reportes/top-biomasa')).data; }
async function getEficiencia() { return (await apiFetch('/reportes/eficiencia')).data; }
async function getPromedioMadurez() { return (await apiFetch('/reportes/promedio-madurez')).data; }
async function compararSimulaciones(id1, id2) { return (await apiFetch(`/reportes/comparar/${id1}/${id2}`)).data; }

window.BIOLAB_API_BASE = API_BASE;
window.API = {
    getEspecies, getEspecie,
    getSimulaciones, getSimulacion, crearSimulacion, actualizarSimulacion, eliminarSimulacion,
    getMediciones, guardarMedicion, guardarMedicionesBatch,
    getDecisiones, guardarDecision,
    getTopBiomasa, getEficiencia, getPromedioMadurez, compararSimulaciones,
    recheck,
    forceDemo: reason => updateMode(true, reason),
    isDemoMode: () => demoMode
};






