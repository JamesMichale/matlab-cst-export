function geo=sf_half_geometry(h,enforceRadius)
% Exact existing circular fillets; clip only the straight equator at each centre.
if nargin<2, enforceRadius=true; end
[h,branches]=sf_half_boundary_config(h);
j=struct('A',h.A,'C',h.C,'radius_constraint',h.radius_constraint);
check=sf_joint_radius_check(j);
if enforceRadius, assert(check.passed,'半周期C半径超出约束'); end
assert(abs(h.A.bore_mm-h.C.bore_mm)<1e-9,'半周期A/C束孔半径必须一致');
connector=h.connector_mm;
if h.auto_connector, connector=(h.period_mm-h.A.length_mm-h.C.length_mm)/2; end
assert(isfinite(connector)&&connector>=0,'半周期连接长度为负或无效；检查周期与腔长');
A=sf_geometry(h.A); C=sf_geometry(h.C);
la=h.A.length_mm/2; lc=h.C.length_mm/2; offset=la+connector; total=offset+lc;
ia=crossing(A.nodes(:,1:2),la,h.A.radius_mm);
ic=crossing(C.nodes(:,1:2),lc,h.C.radius_mm);
tail=A.nodes(ia:end-2,:); tail(:,1)=tail(:,1)-la;
nodes=[0 0 1 0;0 h.A.radius_mm 1 0;tail];
if connector>0, nodes(end+1,:)=[offset h.A.bore_mm 1 0]; end
head=C.nodes(3:ic-1,:); head(:,1)=head(:,1)+offset;
nodes=[nodes;head;total h.C.radius_mm 1 0;total 0 1 0;0 0 1 0];
ia=crossing(A.outline_mm,la,h.A.radius_mm);
last=find(abs(A.outline_mm(:,1)-h.A.length_mm)<1e-9 & abs(A.outline_mm(:,2)-h.A.bore_mm)<1e-9,1,'last');
ic=crossing(C.outline_mm,lc,h.C.radius_mm);
p=[0 0;0 h.A.radius_mm;A.outline_mm(ia:last,:)-[la 0];...
 C.outline_mm(2:ic-1,:)+[offset 0];total h.C.radius_mm;total 0;0 0];
geo=struct('nodes',nodes,'outline_mm',p,'total_length_mm',total,...
 'A_interval_mm',[0 la],'C_interval_mm',[offset total],...
 'connector_mm',connector,'effective_period_mm',2*total,'period_error_mm',2*total-h.period_mm,...
 'physical_wall_segments',2:size(nodes,1)-3,'cut_segments',[1 size(nodes,1)-2],...
 'branches',branches,'geometry',h,'radius_check',check,...
 'boundary',sprintf('A/C centre mirror cuts; %s boundary selection; not paired Bloch boundaries',h.boundary_mode));
end
function i=crossing(p,z,r)
v=find(p(1:end-1,1)<z & p(2:end,1)>z & abs(p(1:end-1,2)-r)<1e-8 & abs(p(2:end,2)-r)<1e-8);
assert(numel(v)==1,'腔中心须位于一段直的赤道外壁，不能截断圆弧'); i=v+1;
end
