function imagenConElipse = drawEllipseOnImage(imagenOriginalLogica, z, a, b, alpha)
% DRAWELLIPSEONIMAGE Dibuja una elipse sobre una imagen lógica.
%
%   imagenConElipse = DRAWELLIPSEONIMAGE(imagenOriginalLogica, z, a, b, alpha)
%       Dibuja una elipse (estableciendo los píxeles a 'true') sobre una
%       imagen lógica 'imagenOriginalLogica' usando los parámetros
%       z (centro [x;y]), a (semieje mayor), b (semieje menor),
%       y alpha (ángulo de rotación).
%
%   Entradas:
%     imagenOriginalLogica - La imagen lógica (binaria) sobre la cual
%                            dibujar la elipse.
%     z                    - Centro de la elipse [x; y].
%     a                    - Longitud del semieje mayor.
%     b                    - Longitud del semieje menor.
%     alpha                - Ángulo de rotación de la elipse (en radianes).
%
%   Salida:
%     imagenConElipse - La imagen lógica original con la elipse dibujada (true).

% Asegurarse de que la imagen de entrada sea lógica
if ~islogical(imagenOriginalLogica)
    error('La entrada imagenOriginalLogica debe ser una imagen lógica (binaria).');
end

% --- Fragmento de código de plotellipse para generar los puntos ---
% Número de puntos para discretizar la elipse
npts = 500; % Más puntos para una elipse más suave si es necesario, 360 es bueno.
t = linspace(0, 2*pi, npts); % Ángulos para el barrido de la elipse

% Matriz de rotación (Q(ALPHA))
Q = [cos(alpha), -sin(alpha);
     sin(alpha), cos(alpha)];

% Puntos de la elipse sin rotación ni traslación, luego transformados
X_ellipse_parametric = Q * [a * cos(t); b * sin(t)] + repmat(z, 1, npts);

% Extraer las coordenadas x e y de los puntos de la elipse
x_elipse = X_ellipse_parametric(1,:);
y_elipse = X_ellipse_parametric(2,:);
% --- Fin del fragmento de código de plotellipse ---

% Redondear las coordenadas a enteros para que correspondan a píxeles
x_elipse_int = round(x_elipse);
y_elipse_int = round(y_elipse);

% Obtener las dimensiones de la imagen
[alto, ancho] = size(imagenOriginalLogica);

% Filtrar los puntos que están fuera de los límites de la imagen
% Los píxeles deben estar dentro de [1, ancho] para x y [1, alto] para y.
idx = x_elipse_int >= 1 & x_elipse_int <= ancho & ...
      y_elipse_int >= 1 & y_elipse_int <= alto;

x_elipse_valid = x_elipse_int(idx);
y_elipse_valid = y_elipse_int(idx);

% Inicializar la imagen de salida con una copia de la imagen original
imagenConElipse = imagenOriginalLogica;

% Dibujar la elipse pixel a pixel
% Establecer los píxeles correspondientes a la elipse a 'true'
% NOTA: Esto dibuja una línea de 1 píxel de grosor.
% Si necesitas un grosor mayor, se requeriría una lógica adicional
% para "engrosar" la línea de píxeles, como en la versión anterior.
for i = 1:length(x_elipse_valid)
    px = x_elipse_valid(i);
    py = y_elipse_valid(i);

    % Establecer el píxel en la imagen lógica a 'true'
    imagenConElipse(py, px) = true;
end

end