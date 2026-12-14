function shape=sf_cell_shape(g)
% Legacy numeric templates are nose cells; new cells declare a shape.
shape='nose'; if isfield(g,'shape'), shape=char(g.shape); end
assert(ismember(shape,{'nose','pillbox'}),'未知腔型：%s',shape);
end
