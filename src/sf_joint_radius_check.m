function r=sf_joint_radius_check(j)
% RC relative to RA, with a nonzero positive physical lower bound checked separately.
enabled=false; percent=30;
if isfield(j,'radius_constraint')
 q=j.radius_constraint;
 assert(isfield(q,'enabled')&&isscalar(q.enabled)&&ismember(q.enabled,[0 1]),'半径限制开关无效');
 assert(isfield(q,'percent')&&isnumeric(q.percent)&&isscalar(q.percent)&&isfinite(q.percent)&&q.percent>=0,'半径百分比须为非负有限数');
 enabled=logical(q.enabled); percent=q.percent;
end
RA=j.A.radius_mm; RC=j.C.radius_mm;
assert(isfinite(RA)&&RA>0&&isfinite(RC)&&RC>0,'A/C半径必须为正数');
delta=abs(RC-RA)/RA*100;
r=struct('enabled',enabled,'percent',percent,'actual_percent',delta,...
 'minimum_mm',max(0,RA*(1-percent/100)),'maximum_mm',RA*(1+percent/100),...
 'passed',~enabled||delta<=percent+1e-9);
end
