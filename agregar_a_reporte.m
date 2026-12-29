function agregar_a_reporte(nombre_archivo, texto_a_agregar)
% AGREGAR_A_REPORTE Agrega un string al final de un archivo de texto.
%
%   agregarStringAArchivo(nombreArchivo, textoAAgregar)
%
%   Esta función abre el archivo especificado en modo de adición ('a') y
%   escribe el 'textoAAgregar' en una nueva línea al final del archivo.
%
%   Entradas:
%     nombreArchivo  - String con el nombre (y ruta si es necesario) del archivo
%                      de texto al que se le desea agregar contenido.
%     textoAAgregar - String con el texto que se desea añadir al final del archivo.

% Abrir el archivo en modo de adición ('a').
% Si el archivo no existe, lo crea. Si existe, añade el contenido al final

fileID = fopen(nombre_archivo, 'a');

% Verificar si el archivo se abrió correctamente
if fileID == -1
    error('No se pudo abrir el archivo "%s" para añadir contenido. Verifica el nombre o los permisos.', nombreArchivo);
end

% Escribir el string en el archivo, seguido de un salto de línea
fprintf(fileID, '%s\n', texto_a_agregar);

% Cerrar el archivo
fclose(fileID);

end