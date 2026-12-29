function [elipse, elipse_borde, a, b] = elipse_mejor_ajuste(imagen_borde)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here

% Hallar puntos del borde

dimensiones = size(imagen_borde);
i = 1;

for fil = 1:dimensiones(1)
    for col = 1:dimensiones(2)
        if imagen_borde(fil, col) == 1
            puntos(1, i) = col;
            puntos(2, i) = fil;
            i = i + 1;
        end
    end
end

[z, a, b, alpha] = fitellipse(puntos, "linear");

imagen_elipse = imagen_borde;
imagen_elipse(imagen_elipse) = 0;
imagen_elipse = drawEllipseOnImage(imagen_elipse, z, a, b, alpha);

se = strel("disk", 5);
elipse = imdilate(imagen_elipse, se);

elipse_borde(:, :, 1) = imsubtract(elipse, imagen_borde);
elipse_borde(:, :, 2) = imagen_borde;
elipse_borde(:, :, 3) = 0;

end