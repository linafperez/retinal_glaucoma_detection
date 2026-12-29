% Proyecto final: Prototipo
% Preprocesamiento copa optica
% Imagenes Medicas
%
% Luciano Alzate Llorente
% lucianoalzatel@javeriana.edu.co
%
% Lina Fernanda Perez Gartner
% linaf-perezg@javeriana.edu.co
%
% Creado: 01-06-2025
% Modificado: 02-06-2025

function imagen_preprocesamiento_copa_optica = preprocesamiento_copa_optica(imagen_original)
%PREPROCESAMIENTO_COPA_OPTICA Preprocesa una imagen de fondo de ojo para segmentar la copa óptica.
%   imagen_preprocesamiento_copa_optica = PREPROCESAMIENTO_COPA_OPTICA(imagen_original)
%   toma una imagen original de fondo de ojo (esperada en formato RGB)
%   y aplica una secuencia de operaciones de preprocesamiento para facilitar
%   la posterior detección o segmentación de la copa óptica.
%
%   El proceso consta de dos partes principales:
%   1.  Cierre Morfológico: Se aplica una operación de cierre morfológico
%       (dilatación seguida de erosión) a cada uno de los canales
%       (Rojo, Verde, Azul) de la imagen. Esto ayuda a rellenar pequeños
%       agujeros en los objetos y a conectar componentes cercanos, lo cual
%       puede ser útil para realzar estructuras como el disco óptico y la copa,
%       suavizando pequeñas imperfecciones y retirando vasos sanguineos.
%       Se utiliza un elemento estructural de disco con un radio de 25 píxeles.
%
%   2.  Transformación al Espacio de Color L*a*b*: La imagen resultante del
%       cierre morfológico se convierte del espacio de color RGB al espacio
%       L*a*b*. Este espacio de color es perceptualmente uniforme, lo que
%       significa que las distancias numéricas en L*a*b* corresponden mejor
%       a las diferencias de color percibidas por el ojo humano. La separación
%       de la luminancia (canal L*) de los componentes cromáticos (canales a* y b*)
%       es ventajosa para la segmentación, ya que la información
%       de brillo y color se maneja de forma independiente.
%
%   Parámetros de entrada:
%     imagen_original - Una matriz de imagen RGB (M x N x 3).
%
%   Parámetros de salida:
%     imagen_preprocesamiento_copa_optica - Una matriz de imagen en el espacio
%                                           de color L*a*b* (M x N x 3) que ha
%                                           sido preprocesada.

% Inicializacion de imagen de salida
imagen_preprocesamiento_copa_optica = zeros(size(imagen_original), 'uint8');


% Parte 1: Cierre morfologico

% Deficion elemento estructural
se = strel('disk', 25);

% Cierre a cada canal del RGB
for c = 1:3
    canal_cerrado = imclose(imagen_original(:,:,c), se);
    imagen_preprocesamiento_copa_optica(:,:,c) = canal_cerrado;
end

%%%
%% Deficion elemento estructural
%se = strel('disk', 10);
%
%% Cierre a cada canal del RGB
%for c = 1:3
%    canal_cerrado = imopen(imagen_original(:,:,c), se);
%    imagen_preprocesamiento_copa_optica(:,:,c) = canal_cerrado;
%end


% Parte 2: Transformacion a espacio L*a*b*

imagen_preprocesamiento_copa_optica = rgb2lab(imagen_preprocesamiento_copa_optica);

end