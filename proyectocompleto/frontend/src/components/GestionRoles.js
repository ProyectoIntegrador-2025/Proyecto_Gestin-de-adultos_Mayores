import React, { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import { rolesService } from '../services/rolesService';

const GestionRoles = () => {
    const { user, hasRole } = useAuth();
    const [roles, setRoles] = useState([]);
    const [permisos, setPermisos] = useState([]);
    const [stats, setStats] = useState(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);
    
    // Estados para modales
    const [showCreateModal, setShowCreateModal] = useState(false);
    const [showEditModal, setShowEditModal] = useState(false);
    const [showCloneModal, setShowCloneModal] = useState(false);
    const [selectedRole, setSelectedRole] = useState(null);
    
    // Formulario
    const [formData, setFormData] = useState({
        nombre: '',
        descripcion: '',
        permisos: []
    });

    const [cloneData, setCloneData] = useState({
        nombre: '',
        descripcion: ''
    });

    // Solo administradores pueden acceder
    const canAccess = hasRole('admin');

    useEffect(() => {
        if (canAccess) {
            loadData();
        }
    }, [canAccess]);

    const loadData = async () => {
        try {
            setLoading(true);
            setError(null);
            
            const [rolesRes, permisosRes, statsRes] = await Promise.all([
                rolesService.getAll(),
                rolesService.getSystemPermissions(),
                rolesService.getStats()
            ]);

            if (rolesRes.success) {
                setRoles(rolesRes.data.roles || rolesRes.data);
            }
            
            if (permisosRes.success) {
                // Try different possible array formats from backend
                const permisosArray = permisosRes.data.permissions || 
                                    permisosRes.data.permissions_array || 
                                    permisosRes.data.permisos ||
                                    Object.keys(permisosRes.data.all_permissions || {}) ||
                                    [];
                setPermisos(permisosArray);
            }
            
            if (statsRes.success) {
                setStats(statsRes.data);
            }

        } catch (error) {
            console.error('Error cargando datos de roles:', error);
            setError('Error cargando los datos de roles');
        } finally {
            setLoading(false);
        }
    };

    const handleInputChange = (e) => {
        const { name, value } = e.target;
        setFormData(prev => ({
            ...prev,
            [name]: value
        }));
    };

    const handlePermisoChange = (permiso) => {
        setFormData(prev => ({
            ...prev,
            permisos: prev.permisos.includes(permiso)
                ? prev.permisos.filter(p => p !== permiso)
                : [...prev.permisos, permiso]
        }));
    };

    const resetForm = () => {
        setFormData({
            nombre: '',
            descripcion: '',
            permisos: []
        });
        setSelectedRole(null);
    };

    const handleCreate = async (e) => {
        e.preventDefault();
        
        try {
            const response = await rolesService.create(formData);
            if (response.success) {
                alert('Rol creado exitosamente');
                setShowCreateModal(false);
                resetForm();
                loadData();
            } else {
                alert('Error: ' + response.message);
            }
        } catch (error) {
            console.error('Error creando rol:', error);
            alert('Error creando el rol');
        }
    };

    const handleUpdate = async (e) => {
        e.preventDefault();
        
        try {
            const response = await rolesService.update(selectedRole.id, formData);
            if (response.success) {
                alert('Rol actualizado exitosamente');
                setShowEditModal(false);
                resetForm();
                loadData();
            } else {
                alert('Error: ' + response.message);
            }
        } catch (error) {
            console.error('Error actualizando rol:', error);
            alert('Error actualizando el rol');
        }
    };

    const handleDelete = async (role) => {
        if (window.confirm(`¿Estás seguro de que deseas eliminar el rol "${role.nombre}"?`)) {
            try {
                const response = await rolesService.delete(role.id);
                if (response.success) {
                    alert('Rol eliminado exitosamente');
                    loadData();
                } else {
                    alert('Error: ' + response.message);
                }
            } catch (error) {
                console.error('Error eliminando rol:', error);
                alert('Error eliminando el rol');
            }
        }
    };

    const handleReactivate = async (role) => {
        try {
            const response = await rolesService.reactivate(role.id);
            if (response.success) {
                alert('Rol reactivado exitosamente');
                loadData();
            } else {
                alert('Error: ' + response.message);
            }
        } catch (error) {
            console.error('Error reactivando rol:', error);
            alert('Error reactivando el rol');
        }
    };

    const handleClone = async (e) => {
        e.preventDefault();
        
        try {
            const response = await rolesService.clone(selectedRole.id, cloneData);
            if (response.success) {
                alert('Rol clonado exitosamente');
                setShowCloneModal(false);
                setCloneData({ nombre: '', descripcion: '' });
                loadData();
            } else {
                alert('Error: ' + response.message);
            }
        } catch (error) {
            console.error('Error clonando rol:', error);
            alert('Error clonando el rol');
        }
    };

    const openEditModal = (role) => {
        setSelectedRole(role);
        setFormData({
            nombre: role.nombre || '',
            descripcion: role.descripcion || '',
            permisos: role.permisos ? role.permisos.split(',') : []
        });
        setShowEditModal(true);
    };

    const openCloneModal = (role) => {
        setSelectedRole(role);
        setCloneData({
            nombre: `${role.nombre} (Copia)`,
            descripcion: role.descripcion || ''
        });
        setShowCloneModal(true);
    };

    // Organizar permisos por módulos
    const permisosOrganizados = (permisos || []).reduce((acc, permiso) => {
        if (typeof permiso === 'string') {
            const [modulo] = permiso.split('.');
            if (!acc[modulo]) {
                acc[modulo] = [];
            }
            acc[modulo].push(permiso);
        } else if (permiso && permiso.key) {
            // Handle permission object format
            const [modulo] = permiso.key.split('.');
            if (!acc[modulo]) {
                acc[modulo] = [];
            }
            acc[modulo].push(permiso.key);
        }
        return acc;
    }, {});

    if (!canAccess) {
        return (
            <div className="container-fluid">
                <div className="alert alert-danger">
                    <h4>Acceso Denegado</h4>
                    <p>No tienes permisos para acceder a esta sección. Solo los administradores pueden gestionar roles.</p>
                </div>
            </div>
        );
    }

    if (loading) {
        return (
            <div className="d-flex justify-content-center align-items-center" style={{ minHeight: '400px' }}>
                <div className="spinner-border text-primary" role="status">
                    <span className="visually-hidden">Cargando...</span>
                </div>
            </div>
        );
    }

    if (error) {
        return (
            <div className="container-fluid">
                <div className="alert alert-danger">
                    <h4>Error</h4>
                    <p>{error}</p>
                    <button className="btn btn-primary" onClick={loadData}>
                        Reintentar
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="container-fluid">
            <div className="d-flex justify-content-between align-items-center mb-4">
                <h2>
                    <i className="bi bi-shield-lock me-2"></i>
                    Gestión de Roles y Permisos
                </h2>
                <div className="d-flex gap-2">
                    <div className="badge bg-success">
                        {roles.filter(r => r.activo).length} Activos
                    </div>
                    <button 
                        className="btn btn-primary"
                        onClick={() => setShowCreateModal(true)}
                    >
                        <i className="bi bi-plus-circle me-2"></i>
                        Nuevo Rol
                    </button>
                </div>
            </div>

            {/* Estadísticas rápidas */}
            {stats && (
                <div className="row mb-4">
                    <div className="col-md-3">
                        <div className="card">
                            <div className="card-body text-center">
                                <h5 className="card-title">Total Roles</h5>
                                <h2 className="text-primary">{stats.totalRoles || 0}</h2>
                            </div>
                        </div>
                    </div>
                    <div className="col-md-3">
                        <div className="card">
                            <div className="card-body text-center">
                                <h5 className="card-title">Activos</h5>
                                <h2 className="text-success">{stats.rolesActivos || 0}</h2>
                            </div>
                        </div>
                    </div>
                    <div className="col-md-3">
                        <div className="card">
                            <div className="card-body text-center">
                                <h5 className="card-title">Usuarios Asignados</h5>
                                <h2 className="text-info">{stats.usuariosConRoles || 0}</h2>
                            </div>
                        </div>
                    </div>
                    <div className="col-md-3">
                        <div className="card">
                            <div className="card-body text-center">
                                <h5 className="card-title">Permisos Disponibles</h5>
                                <h2 className="text-warning">{permisos.length}</h2>
                            </div>
                        </div>
                    </div>
                </div>
            )}

            {/* Tabla de roles */}
            <div className="card">
                <div className="card-header">
                    <h5 className="mb-0">Lista de Roles</h5>
                </div>
                <div className="card-body">
                    <div className="table-responsive">
                        <table className="table table-striped table-hover">
                            <thead className="table-dark">
                                <tr>
                                    <th>Nombre</th>
                                    <th>Descripción</th>
                                    <th>Permisos</th>
                                    <th>Usuarios Asignados</th>
                                    <th>Estado</th>
                                    <th>Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                                {roles.map(role => (
                                    <tr key={role.id}>
                                        <td>
                                            <strong>{role.nombre}</strong>
                                        </td>
                                        <td>
                                            <small>{role.descripcion || '-'}</small>
                                        </td>
                                        <td>
                                            <span className="badge bg-info">
                                                {role.permisos ? role.permisos.split(',').length : 0} permisos
                                            </span>
                                        </td>
                                        <td>
                                            <span className="badge bg-secondary">
                                                {role.usuarios_count || 0} usuarios
                                            </span>
                                        </td>
                                        <td>
                                            {role.activo ? (
                                                <span className="badge bg-success">Activo</span>
                                            ) : (
                                                <span className="badge bg-secondary">Inactivo</span>
                                            )}
                                        </td>
                                        <td>
                                            <div className="btn-group" role="group">
                                                <button
                                                    className="btn btn-sm btn-outline-primary"
                                                    title="Editar rol"
                                                    onClick={() => openEditModal(role)}
                                                >
                                                    <i className="bi bi-pencil"></i>
                                                </button>
                                                
                                                <button
                                                    className="btn btn-sm btn-outline-info"
                                                    title="Clonar rol"
                                                    onClick={() => openCloneModal(role)}
                                                >
                                                    <i className="bi bi-files"></i>
                                                </button>

                                                {role.activo ? (
                                                    <button
                                                        className="btn btn-sm btn-outline-danger"
                                                        title="Desactivar rol"
                                                        onClick={() => handleDelete(role)}
                                                    >
                                                        <i className="bi bi-x-circle"></i>
                                                    </button>
                                                ) : (
                                                    <button
                                                        className="btn btn-sm btn-outline-success"
                                                        title="Reactivar rol"
                                                        onClick={() => handleReactivate(role)}
                                                    >
                                                        <i className="bi bi-check-circle"></i>
                                                    </button>
                                                )}
                                            </div>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            {/* Modal Crear Rol */}
            {showCreateModal && (
                <div className="modal show" style={{ display: 'block' }}>
                    <div className="modal-dialog modal-xl">
                        <div className="modal-content">
                            <div className="modal-header">
                                <h5 className="modal-title">Crear Nuevo Rol</h5>
                                <button 
                                    type="button" 
                                    className="btn-close"
                                    onClick={() => { setShowCreateModal(false); resetForm(); }}
                                ></button>
                            </div>
                            <form onSubmit={handleCreate}>
                                <div className="modal-body">
                                    <div className="row">
                                        <div className="col-md-6">
                                            <div className="mb-3">
                                                <label className="form-label">Nombre del Rol *</label>
                                                <input
                                                    type="text"
                                                    className="form-control"
                                                    name="nombre"
                                                    value={formData.nombre}
                                                    onChange={handleInputChange}
                                                    required
                                                />
                                            </div>
                                        </div>
                                        <div className="col-md-6">
                                            <div className="mb-3">
                                                <label className="form-label">Descripción</label>
                                                <input
                                                    type="text"
                                                    className="form-control"
                                                    name="descripcion"
                                                    value={formData.descripcion}
                                                    onChange={handleInputChange}
                                                />
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div className="mb-3">
                                        <label className="form-label">Permisos</label>
                                        <div className="row">
                                            {Object.entries(permisosOrganizados).map(([modulo, permisosModulo]) => (
                                                <div key={modulo} className="col-md-6 mb-3">
                                                    <h6 className="text-primary">
                                                        <i className="bi bi-folder me-1"></i>
                                                        {modulo.charAt(0).toUpperCase() + modulo.slice(1)}
                                                    </h6>
                                                    {permisosModulo.map(permiso => (
                                                        <div key={permiso} className="form-check">
                                                            <input
                                                                className="form-check-input"
                                                                type="checkbox"
                                                                id={`permiso-${permiso}`}
                                                                checked={formData.permisos.includes(permiso)}
                                                                onChange={() => handlePermisoChange(permiso)}
                                                            />
                                                            <label className="form-check-label" htmlFor={`permiso-${permiso}`}>
                                                                <small>{permiso}</small>
                                                            </label>
                                                        </div>
                                                    ))}
                                                </div>
                                            ))}
                                        </div>
                                    </div>
                                </div>
                                <div className="modal-footer">
                                    <button 
                                        type="button" 
                                        className="btn btn-secondary"
                                        onClick={() => { setShowCreateModal(false); resetForm(); }}
                                    >
                                        Cancelar
                                    </button>
                                    <button type="submit" className="btn btn-primary">
                                        Crear Rol
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            )}

            {/* Modal Editar Rol */}
            {showEditModal && selectedRole && (
                <div className="modal show" style={{ display: 'block' }}>
                    <div className="modal-dialog modal-xl">
                        <div className="modal-content">
                            <div className="modal-header">
                                <h5 className="modal-title">
                                    Editar Rol: {selectedRole.nombre}
                                </h5>
                                <button 
                                    type="button" 
                                    className="btn-close"
                                    onClick={() => { setShowEditModal(false); resetForm(); }}
                                ></button>
                            </div>
                            <form onSubmit={handleUpdate}>
                                <div className="modal-body">
                                    <div className="row">
                                        <div className="col-md-6">
                                            <div className="mb-3">
                                                <label className="form-label">Nombre del Rol *</label>
                                                <input
                                                    type="text"
                                                    className="form-control"
                                                    name="nombre"
                                                    value={formData.nombre}
                                                    onChange={handleInputChange}
                                                    required
                                                />
                                            </div>
                                        </div>
                                        <div className="col-md-6">
                                            <div className="mb-3">
                                                <label className="form-label">Descripción</label>
                                                <input
                                                    type="text"
                                                    className="form-control"
                                                    name="descripcion"
                                                    value={formData.descripcion}
                                                    onChange={handleInputChange}
                                                />
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div className="mb-3">
                                        <label className="form-label">Permisos</label>
                                        <div className="row">
                                            {Object.entries(permisosOrganizados).map(([modulo, permisosModulo]) => (
                                                <div key={modulo} className="col-md-6 mb-3">
                                                    <h6 className="text-primary">
                                                        <i className="bi bi-folder me-1"></i>
                                                        {modulo.charAt(0).toUpperCase() + modulo.slice(1)}
                                                    </h6>
                                                    {permisosModulo.map(permiso => (
                                                        <div key={permiso} className="form-check">
                                                            <input
                                                                className="form-check-input"
                                                                type="checkbox"
                                                                id={`edit-permiso-${permiso}`}
                                                                checked={formData.permisos.includes(permiso)}
                                                                onChange={() => handlePermisoChange(permiso)}
                                                            />
                                                            <label className="form-check-label" htmlFor={`edit-permiso-${permiso}`}>
                                                                <small>{permiso}</small>
                                                            </label>
                                                        </div>
                                                    ))}
                                                </div>
                                            ))}
                                        </div>
                                    </div>
                                </div>
                                <div className="modal-footer">
                                    <button 
                                        type="button" 
                                        className="btn btn-secondary"
                                        onClick={() => { setShowEditModal(false); resetForm(); }}
                                    >
                                        Cancelar
                                    </button>
                                    <button type="submit" className="btn btn-primary">
                                        Actualizar Rol
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            )}

            {/* Modal Clonar Rol */}
            {showCloneModal && selectedRole && (
                <div className="modal show" style={{ display: 'block' }}>
                    <div className="modal-dialog">
                        <div className="modal-content">
                            <div className="modal-header">
                                <h5 className="modal-title">
                                    Clonar Rol: {selectedRole.nombre}
                                </h5>
                                <button 
                                    type="button" 
                                    className="btn-close"
                                    onClick={() => setShowCloneModal(false)}
                                ></button>
                            </div>
                            <form onSubmit={handleClone}>
                                <div className="modal-body">
                                    <div className="mb-3">
                                        <label className="form-label">Nombre del Nuevo Rol *</label>
                                        <input
                                            type="text"
                                            className="form-control"
                                            value={cloneData.nombre}
                                            onChange={(e) => setCloneData(prev => ({...prev, nombre: e.target.value}))}
                                            required
                                        />
                                    </div>
                                    <div className="mb-3">
                                        <label className="form-label">Descripción</label>
                                        <input
                                            type="text"
                                            className="form-control"
                                            value={cloneData.descripcion}
                                            onChange={(e) => setCloneData(prev => ({...prev, descripcion: e.target.value}))}
                                        />
                                    </div>
                                    <div className="alert alert-info">
                                        <i className="bi bi-info-circle me-2"></i>
                                        El nuevo rol se creará con los mismos permisos que el rol original.
                                    </div>
                                </div>
                                <div className="modal-footer">
                                    <button 
                                        type="button" 
                                        className="btn btn-secondary"
                                        onClick={() => setShowCloneModal(false)}
                                    >
                                        Cancelar
                                    </button>
                                    <button type="submit" className="btn btn-primary">
                                        <i className="bi bi-files me-2"></i>
                                        Clonar Rol
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
};

export default GestionRoles;