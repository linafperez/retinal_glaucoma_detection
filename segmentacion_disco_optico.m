% Proyecto final: Prototipo
% Segmentacion disco optico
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

function imagen_segmentacion_disco_optico = segmentacion_disco_optico(imagen_disco_optico_preprocesada)
%SEGMENTACION_DISCO_OPTICO Segmenta el disco óptico en una imagen de fondo de ojo.
%   imagen_segmentacion_disco_optico = segmentacion_disco_optico(imagen_disco_optico_preprocesada)
%
%   Esta función recibe una imagen de fondo de ojo preprocesada en el espacio de color HSV
%   y aplica un algoritmo de K-means junto con técnicas de procesamiento de imágenes
%   para generar una máscara binaria que representa la región del disco óptico.
%
%   Entradas:
%   - imagen_disco_optico_preprocesada: Imagen de fondo de ojo preprocesada en formato HSV.
%     Se espera que el preprocesamiento ya haya realzado las características del disco óptico.
%
%   Salida:
%   - imagen_segmentacion_disco_optico: Máscara binaria que delimita el disco óptico.


% Trasladas a valor tipo single la imagen de entrada en HSV
imagen_disco_optico_preprocesada = single(imagen_disco_optico_preprocesada);

% Extracción del canal V
canal_V = imagen_disco_optico_preprocesada(:, :, 3);

% Algoritmo de K-means con K=5 y 5 iteraciones
K = 5;
matriz_etiquetas = imsegkmeans(canal_V , K, 'NumAttempts', 5);

promedio = zeros(1, K);

for clust = 1:K
    cluster = canal_V;
    cluster(matriz_etiquetas ~= clust) = 0;
    promedio(1, clust) = mean(mean(cluster(cluster ~= 0)));
end

[promedio_max, k] = max(promedio);

% MÁSCARA TIPO 2

cluster = hsv2rgb(imagen_disco_optico_preprocesada);
canal_rojo = cluster(:, :, 1);
canal_verde = cluster(:, :, 2);
canal_azul = cluster(:, :, 3);

canal_rojo(matriz_etiquetas ~= k) = 0;
canal_verde(matriz_etiquetas ~= k) = 0;
canal_azul(matriz_etiquetas ~= k) = 0;

cluster(:, :, 1) = canal_rojo;
cluster(:, :, 2) = canal_verde;
cluster(:, :, 3) = canal_azul;

figure, imshow(cluster)


mascara_2 = canal_V;
mascara_2(matriz_etiquetas ~= k) = 0;

umbralizacion_2 = multithresh(mascara_2(mascara_2 ~= 0), 2);
niveles_2 = imquantize(mascara_2, umbralizacion_2);

mascara_2(niveles_2 ~= 3) = 0;
mascara_2 = imbinarize(mascara_2);

se = strel("disk", 8);
mascara_2 = imerode(mascara_2, se);

se = strel("disk", 25);
mascara_2 = imopen(mascara_2, se);

imagen_segmentacion_disco_optico = mascara_2;
end