function tests = test_export
tests = functiontests(localfunctions);
end

function testPairedExportIsComplete(testCase)
folder = string(tempname); cleanup = onCleanup(@()removeFolder(folder)); %#ok<NASGU>
verifyEqual(testCase,demo_export(folder),folder);
config = jsondecode(fileread(fullfile(folder,'cst_half_config.json')));
cases = jsondecode(fileread(fullfile(folder,'cst_cases.json')));
verifyEqual(testCase,sort(fieldnames(config.config)),{'beta';'target_frequency_MHz'});
verifyEqual(testCase,numel(cases),4);
verifyEqual(testCase,config.geometry.effective_period_mm,config.half.period_mm,'AbsTol',1e-9);
verifyEqual(testCase,config.geometry.outline_mm(1,:),config.geometry.outline_mm(end,:));
verifyTrue(testCase,all(isfinite(config.geometry.outline_mm(:))));
verifyFalse(testCase,config.mesh_converged);
verifyFalse(testCase,config.mode_verified);
verifyFalse(testCase,config.stopband_verified);
before = fileread(fullfile(folder,'cst_half_config.json'));
rejected = false;
try
    demo_export(folder);
catch err
    rejected = contains(err.message,'existing paths are not overwritten');
end
verifyTrue(testCase,rejected);
verifyEqual(testCase,fileread(fullfile(folder,'cst_half_config.json')),before);
end

function testOnlyExplicitFieldsAreExported(testCase)
seed = string(tempname); out = string(tempname);
cleanup = onCleanup(@()removeFolders(seed,out)); %#ok<NASGU>
demo_export(seed);
sample = jsondecode(fileread(fullfile(seed,'cst_half_config.json')));
h = sample.half; c = sample.config;
h.notes = 'FIXTURE_METADATA';
h.boundary_mode = 'custom';
h.A.private_path = 'FIXTURE_METADATA';
h.radius_constraint.info = 'FIXTURE_METADATA';
c.private_note = 'FIXTURE_METADATA';
sf_export_cst_half(out,c,h);
raw = fileread(fullfile(out,'cst_half_config.json'));
verifyFalse(testCase,contains(raw,'FIXTURE_METADATA'));
verifyFalse(testCase,isfile(fullfile(out,'cst_cases.json')));
d = jsondecode(raw);
verifyEqual(testCase,d.half.boundary_mode,'custom');
end

function removeFolders(a,b)
removeFolder(a);
removeFolder(b);
end

function removeFolder(folder)
if isfolder(folder), rmdir(folder,'s'); end
end
