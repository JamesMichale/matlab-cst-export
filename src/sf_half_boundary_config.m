function [h,branches]=sf_half_boundary_config(h)
% Backward compatible boundary selection; A/C labels only for the paired case.
if ~isfield(h,'boundary_mode'), h.boundary_mode='paired'; end
if ~isfield(h,'left_wall'), h.left_wall='PEC'; end
if ~isfield(h,'right_wall'), h.right_wall='PMC'; end
assert((ischar(h.boundary_mode)||isstring(h.boundary_mode))&&isscalar(string(h.boundary_mode)),'边界模式须为paired或custom');
h.boundary_mode=char(h.boundary_mode);
assert(ismember(h.boundary_mode,{'paired','custom'}),'边界模式须为paired或custom');
for key={'left_wall','right_wall'}
 v=h.(key{1}); assert((ischar(v)||isstring(v))&&isscalar(string(v)),'边界须为PEC或PMC');
 h.(key{1})=upper(char(v)); assert(ismember(h.(key{1}),{'PEC','PMC'}),'边界须为PEC或PMC');
end
if strcmp(h.boundary_mode,'paired')
 branches=struct('name',{'A','C'},'left_nbs',{1,0},'right_nbs',{0,1},...
  'left_wall',{'PEC','PMC'},'right_wall',{'PMC','PEC'});
else
 branches=struct('name','custom','left_nbs',double(strcmp(h.left_wall,'PEC')),...
  'right_nbs',double(strcmp(h.right_wall,'PEC')),'left_wall',h.left_wall,'right_wall',h.right_wall);
end
end
