% Proyecto final: Prototipo
% Segmentacion copa optica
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

function imagen_segmentacion_copa_optica = segmentacion_copa_optica(imagen_copa_optica_preprocesada, mascara_disco_optico)
%SEGMENTACION_COPA_OPTICA Segmenta la copa óptica en una imagen de fondo de ojo.
%   imagen_segmentacion_copa_optica = segmentacion_copa_optica(imagen_copa_optica_preprocesada, mascara_disco_optico)
%
%   Esta función toma una imagen de fondo de ojo preprocesada (en espacio de color CIELAB)
%   y una máscara del disco óptico para identificar y segmentar la copa óptica.
%   Utiliza el algoritmo de K-means seguido de procesamiento morfológico
%   para obtener una máscara binaria de la copa.
%
%   Entradas:
%   - imagen_copa_optica_preprocesada: Imagen de fondo de ojo en espacio CIELAB,
%     previamente procesada (ej. normalizada, realzada).
%   - mascara_disco_optico: Máscara binaria que delimita la región del disco óptico,
%     donde se buscará la copa.
%
%   Salida:
%   - imagen_segmentacion_copa_optica: Máscara binaria de la copa óptica segmentada.

imagen_copa_optica_preprocesada = single(imagen_copa_optica_preprocesada);
%figure, imshow(lab2rgb(imagen_copa_optica_preprocesada))
for c = 1:3
    canal = imagen_copa_optica_preprocesada(:, :, c);
    canal(~mascara_disco_optico) = 0;
    imagen_copa_optica_preprocesada(:, :, c) = canal;
end
%figure, imshow(lab2rgb(imagen_copa_optica_preprocesada))
%figure, imshow(imagen_copa_optica_preprocesada(:, :, 2))

% Algoritmo de K-means con K=5 y 5 iteraciones
K = 5;
matriz_etiquetas = imsegkmeans(imagen_copa_optica_preprocesada , K, 'NumAttempts', 5);

minimos = zeros(1, K);

for clust = 1:K
    cluster_S = imagen_copa_optica_preprocesada(:, :, 2);
    cluster_S(matriz_etiquetas ~= clust) = 0;
    minimos(1, clust) = mean(mean(cluster_S(cluster_S ~= 0)));
end

[minimo_absoluto, k] = min(minimos);

cluster_S = imagen_copa_optica_preprocesada(:, :, 2);
cluster_S(matriz_etiquetas ~= k) = 0;
figure, imshow(cluster_S)

cluster = lab2rgb(imagen_copa_optica_preprocesada);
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

mascara = rgb2gray(cluster);
mascara = imbinarize(mascara);

se = strel('disk', 10);
imagen_segmentacion_copa_optica = imopen(mascara, se);

end