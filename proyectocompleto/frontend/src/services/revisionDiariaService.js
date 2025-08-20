import { apiUtils } from './apiUtils';

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:5001/api';

export const revisionDiariaService = {
    // Obtener revisiones por adulto mayor
    getByAdulto: async (codigoAdulto, dias = 30) => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria/adulto/${codigoAdulto}?dias=${dias}`, {
                method: 'GET',
                headers: apiUtils.getAuthHeaders(),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error obteniendo revisiones diarias:', error);
            throw error;
        }
    },

    // Crear nueva revisión diaria
    create: async (revisionData) => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria`, {
                method: 'POST',
                headers: apiUtils.getAuthHeaders(),
                body: JSON.stringify(revisionData),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error creando revisión diaria:', error);
            throw error;
        }
    },

    // Actualizar revisión diaria
    update: async (idRevision, revisionData) => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria/${idRevision}`, {
                method: 'PUT',
                headers: apiUtils.getAuthHeaders(),
                body: JSON.stringify(revisionData),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error actualizando revisión diaria:', error);
            throw error;
        }
    },

    // Obtener revisiones pendientes para hoy
    getPendientes: async () => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria/pendientes`, {
                method: 'GET',
                headers: apiUtils.getAuthHeaders(),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error obteniendo revisiones pendientes:', error);
            throw error;
        }
    },

    // Obtener estadísticas de revisiones
    getStats: async () => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria/stats`, {
                method: 'GET',
                headers: apiUtils.getAuthHeaders(),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error obteniendo estadísticas:', error);
            throw error;
        }
    },

    // Eliminar revisión diaria
    delete: async (idRevision) => {
        try {
            const response = await fetch(`${API_BASE_URL}/revision-diaria/${idRevision}`, {
                method: 'DELETE',
                headers: apiUtils.getAuthHeaders(),
            });
            
            const data = await response.json();
            return data;
        } catch (error) {
            console.error('Error eliminando revisión diaria:', error);
            throw error;
        }
    }
};