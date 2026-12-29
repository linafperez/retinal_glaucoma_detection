% Proyecto final: Prototipo
% Preprocesamiento disco optico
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

function imagen_preprocesamiento_disco_optico = preprocesamiento_disco_optico(imagen_original)
%PREPROCESAMIENTO_DISCO_OPTICO Preprocesa una imagen de fondo de ojo para realzar el disco óptico.
%   imagen_preprocesamiento_disco_optico = PREPROCESAMIENTO_DISCO_OPTICO(imagen_original)
%   toma una imagen original de fondo de ojo (esperada en formato RGB)
%   y aplica una secuencia de operaciones de preprocesamiento para facilitar
%   la posterior segmentación del disco óptico.
%
%   El proceso consta de tres partes principales:
%   1.  Apertura y Cierre Morfológico en el Canal Rojo: Se extrae el canal
%       rojo de la imagen original. Sobre este canal, se aplican consecutivamente
%       una operación de apertura morfológica (erosión seguida de dilatación)
%       y luego una operación de cierre morfológico (dilatación seguida de erosión).
%       Ambas operaciones utilizan un elemento estructural de disco con un
%       radio de 25 píxeles. Esto ayuda a eliminar pequeños objetos brillantes
%       o ruidos (apertura) y a rellenar pequeños agujeros y conectar
%       componentes cercanos (cierre) y a eliminar vasos sanguíneos, lo cual es
%       útil para realzar la estructura del disco óptico.
%       El canal rojo procesado reemplaza el canal rojo original en la imagen.
%
%   2.  Transformación a Espacio HSV y Ecualización del Canal V: La imagen
%       (con el canal rojo modificado) se convierte del espacio de color RGB
%       al espacio HSV (Tono, Saturación, Valor). Posteriormente, se aplica
%       una ecualización de histograma al canal V (Valor o Brillo) de la imagen HSV.
%       La ecualización de histograma mejora el contraste de la imagen
%       distribuyendo los valores de brillo de manera más uniforme, lo que
%       puede hacer que el disco óptico sea más prominente.
%
%   3.  Transformación a Espacio L*a*b*: La imagen, ahora en el espacio HSV
%       y con el canal V ecualizado, se convierte de nuevo a RGB y luego
%       al espacio de color L*a*b*. El espacio L*a*b* es perceptualmente
%       uniforme y separa la luminancia (L*) de los componentes cromáticos (a* y b*),
%       lo que es beneficioso para algoritmos de segmentación posteriores.
%
%   Parámetros de entrada:
%     imagen_original - Una matriz de imagen RGB (M x N x 3).
%
%   Parámetros de salida:
%     imagen_preprocesamiento_disco_optico - Una matriz de imagen en el espacio
%                                           de color L*a*b* (M x N x 3) que ha
%                                           sido preprocesada.

% Inicializacion de imagen de salida
imagen_preprocesamiento_disco_optico = imagen_original;

%% Parte 1: Apertura y cierre morfológico en canal rojo del RGB

% Defición elemento estructural
se = strel('disk', 25);

canal_rojo = imagen_preprocesamiento_disco_optico(:, :, 1);

canal_rojo_abierto_cerrado = imclose(imopen(canal_rojo, se), se);
imagen_preprocesamiento_disco_optico(:,:,1) = canal_rojo_abierto_cerrado;

imagen_preprocesamiento_disco_optico = rgb2hsv(imagen_preprocesamiento_disco_optico);

end