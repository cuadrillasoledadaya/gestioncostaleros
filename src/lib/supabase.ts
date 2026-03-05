import { insforge } from './insforge';

// Proxy para adaptar la API de InsForge a la estructura de Supabase (compatibilidad)
const handler = {
    get(target: any, prop: string | symbol, receiver: any) {
        // Redirigir .from() a .database.from()
        if (prop === 'from') {
            return (table: string) => target.database.from(table);
        }
        // Redirigir .rpc() a .database.rpc()
        if (prop === 'rpc') {
            return (fn: string, args: any) => target.database.rpc(fn, args);
        }

        // Manejar el objeto 'auth' para asegurar compatibilidad con onAuthStateChange
        if (prop === 'auth') {
            const auth = target.auth;
            if (auth && !auth.onAuthStateChange) {
                // Mock de onAuthStateChange si no existe en el SDK de InsForge
                auth.onAuthStateChange = (callback: any) => {
                    // Retornar un objeto de suscripción falso
                    return {
                        data: {
                            subscription: {
                                unsubscribe: () => { }
                            }
                        }
                    };
                };
            }
            return auth;
        }

        return Reflect.get(target, prop, receiver);
    }
};

export const createClient = () => new Proxy(insforge, handler);
export const supabase = createClient();


