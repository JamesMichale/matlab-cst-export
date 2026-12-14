function folder = demo_export(folder)
%DEMO_EXPORT Synthetic geometry fixture; not a solver or engineering design.
arguments
    folder (1,1) string = string(tempname)
end
a = struct('shape','pillbox','length_mm',20,'radius_mm',11,'bore_mm',3, ...
    'end_offset_mm',2,'wall_radius_mm',1,'bore_edge_radius_mm',0.5);
c = a; c.length_mm = 14; c.radius_mm = 9;
h = struct('A',a,'C',c,'connector_mm',2,'period_mm',38,'auto_connector',false, ...
    'radius_constraint',struct('enabled',false,'percent',0));
p = struct('target_frequency_MHz',1,'beta',0.5);
folder = sf_export_cst_half(folder,p,h);
end
