function fields=sf_cell_fields(g)
% Only physically active, numeric geometry inputs; never include metadata.
if strcmp(sf_cell_shape(g),'pillbox')
 fields={'length_mm';'radius_mm';'bore_mm';'end_offset_mm';'wall_radius_mm';'bore_edge_radius_mm'};
else
 fields={'length_mm';'radius_mm';'bore_mm';'gap_mm';'angle_deg';'nose_radius_mm';'root_radius_mm';'wall_radius_mm';'end_offset_mm'};
end
end
