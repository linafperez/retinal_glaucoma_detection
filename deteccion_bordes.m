% Proyecto final: Prototipo
% Deteccion de bordes de copa y disco opticos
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

function imagen_borde = deteccion_bordes(imagen_segmentada)
%DETECCION_BORDES Realiza la detección y refinamiento de bordes en una imagen segmentada.
%   imagen_borde = deteccion_bordes(imagen_segmentada)
%
%   Esta función toma una imagen binaria o de máscara segmentada y aplica
%   el algoritmo de detección de bordes Canny. Luego, refina los bordes
%   detectados mediante operaciones morfológicas de dilatación y erosión
%   para obtener una representación clara y conectada del contorno.
%
%   Entradas:
%   - imagen_segmentada: Una imagen binaria (máscara) resultante de un
%     proceso de segmentación (por ejemplo, disco óptico o copa óptica).
%
%   Salida:
%   - imagen_borde: Una imagen binaria que contiene los bordes refinados
%     de la estructura segmentada.

bordes = edge(imagen_segmentada, "canny");

se = strel("disk", 5);
imagen_borde = imdilate(bordes, se);

se = strel("disk", 3);
imagen_borde = imerode(imagen_borde, se); % Sera que sí, será que no? Recordar línea de procesamiento

end