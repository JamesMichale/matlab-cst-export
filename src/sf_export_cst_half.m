function folder = sf_export_cst_half(folder, physical, half)
%SF_EXPORT_CST_HALF Export explicit caller-owned inputs; no run archive.
% New directory only. No solver is launched or result claimed.
arguments
    folder (1,1) string
    physical (1,1) struct
    half (1,1) struct
end
validateattributes(physical.target_frequency_MHz,{'numeric'}, ...
    {'real','finite','scalar','positive'});
validateattributes(physical.beta,{'numeric'}, ...
    {'real','finite','scalar','>',0,'<=',1});
cfg = struct('target_frequency_MHz',physical.target_frequency_MHz, ...
    'beta',physical.beta);
h = struct('A',publicCell(half.A),'C',publicCell(half.C));
validateattributes(half.period_mm,{'numeric'},{'real','finite','scalar','positive'});
validateattributes(half.connector_mm,{'numeric'},{'real','finite','scalar','nonnegative'});
validateattributes(half.auto_connector,{'logical','numeric'},{'scalar'});
assert(ismember(half.auto_connector,[0 1]),'Invalid automatic connector flag');
validateattributes(half.radius_constraint.enabled,{'logical','numeric'},{'scalar'});
assert(ismember(half.radius_constraint.enabled,[0 1]),'Invalid radius constraint flag');
validateattributes(half.radius_constraint.percent,{'numeric'}, ...
    {'real','finite','scalar','nonnegative'});
h.period_mm = double(half.period_mm);
h.connector_mm = double(half.connector_mm);
h.auto_connector = logical(half.auto_connector);
h.radius_constraint = struct('enabled',logical(half.radius_constraint.enabled), ...
    'percent',double(half.radius_constraint.percent));
for k = {'boundary_mode','left_wall','right_wall'}
    key = k{1};
    if isfield(half,key), h.(key) = half.(key); end
end
h = sf_half_boundary_config(h);
geo = sf_half_geometry(h);
assert(strlength(folder) > 0 && ~isfile(folder) && ~isfolder(folder), ...
    'Choose a new output directory; existing paths are not overwritten.');
[ok,msg] = mkdir(folder);
assert(ok,'Cannot create export directory: %s',msg);
sf_json(fullfile(folder,'cst_half_config.json'),struct('config',cfg,'half',h, ...
    'geometry',geo,'mesh_converged',false,'mode_verified',false,'stopband_verified',false));
% The paired case manifest is meaningful only for paired boundary selections.
if strcmp(h.boundary_mode,'paired')
    cases = struct('model',{'ACA','ACA','CAC','CAC'}, ...
        'boundary',{'pec','pmc','pmc','pec'},'branch',{'A','C','A','C'});
    sf_json(fullfile(folder,'cst_cases.json'),cases);
end
end

function g = publicCell(input)
g = struct('shape',sf_cell_shape(input));
fields = sf_cell_fields(input);
for k = 1:numel(fields)
    name = fields{k};
    validateattributes(input.(name),{'numeric'},{'real','finite','scalar','positive'});
    g.(name) = double(input.(name));
end
end
