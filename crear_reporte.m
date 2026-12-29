function nombre_reporte = crear_reporte(ruta)
%CREAR_REPORTE Crea un nuevo archivo de reporte para el análisis de imágenes oftalmológicas.
%   nombre_reporte = crear_reporte(ruta)
%
%   Esta función genera un archivo de texto con un nombre basado en la fecha y hora actual.
%   El archivo se inicializa con una fila de encabezados para registrar datos
%   relacionados con el análisis de imágenes de fondo de ojo, como la relación
%   copa-disco (RCD), el diámetro del disco (D), el diagnóstico de glaucoma,
%   y el tiempo de procesamiento.
%
%   Entradas:
%   - ruta: Cadena de texto que especifica el directorio donde se creará el archivo de reporte.
%
%   Salida:
%   - nombre_reporte: Cadena de texto con el nombre completo del archivo de reporte creado
%     (por ejemplo, 'reporte_20250605_093000.txt').ion goes here

% Obtener la fecha y hora actuales
fecha_hora_actual = datetime('now', 'Format', 'yyyyMMdd_HHmmss');

% Formar el nombre del archivo
nombre_reporte = sprintf('reporte_%s.txt', fecha_hora_actual);

% Abrir el archivo en modo escritura ('w').
fileID = fopen(ruta + nombre_reporte, 'w');

% Verificar si el archivo se abrió correctamente
if fileID == -1
    error('No se pudo crear o abrir el archivo "%s". Por favor, verifica los permisos.', nombreArchivo);
end

% Escribir el encabezado en la primera línea del archivo
fprintf(fileID, 'archivo; RCD; D; glaucoma; tiempo\n');

% Cerrar el archivo para guardar los cambios
fclose(fileID);
end