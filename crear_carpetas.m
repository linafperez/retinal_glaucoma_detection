% Proyecto final: Prototipo
% Creacion de carpetas
% Imagenes Medicas
%
% Luciano Alzate Llorente
% lucianoalzatel@javeriana.edu.co
%
% Lina Fernanda Perez Gartner
% linaf-perezg@javeriana.edu.co
%
% Creado: 01-06-2025
% Modificado: 01-06-2025

function crear_carpetas(nombres_carpetas)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here

for i = 1:length(nombres_carpetas)
    if ~isfolder(nombres_carpetas(i))
        [status, msg, msgID] = mkdir(nombres_carpetas(i));
        if ~status
            fprintf('Error al crear carpeta %s: %s\n', nombres_carpetas(i), msg);
            return;
        end
    end
end

end