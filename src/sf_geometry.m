function geo = sf_geometry(g)
% Full upper vacuum contour, z/r in mm. Exact tangent circular fillets.
% gap_mm is distance between rounded nose extremities, not virtual vertices.
shape=sf_cell_shape(g); fields=sf_cell_fields(g);
for k=1:numel(fields)
 v=g.(fields{k}); assert(isnumeric(v)&&isscalar(v)&&isfinite(v)&&v>0,'Positive finite geometry required: %s',fields{k});
end
if strcmp(shape,'pillbox')
 L=g.length_mm;R=g.radius_mm;a=g.bore_mm;t=g.end_offset_mm;rw=g.wall_radius_mm;rb=g.bore_edge_radius_mm;
 assert(rb<t&&2*(t+rw)<L&&R>a+rw+rb,'无鼻锥C圆角或尺寸无效');
 P=[0 0;0 a;t a;t R;L-t R;L-t a;L a;L 0];
 rad=[0 0 rb rw rw rb 0 0];
else
L=g.length_mm; R=g.radius_mm; a=g.bore_mm; t=g.end_offset_mm;
th=deg2rad(g.angle_deg); rn=g.nose_radius_mm;
assert(th>deg2rad(10)&&th<deg2rad(85),'Angle must be 10..85 deg');
assert(g.gap_mm<L-2*t && R>a && L>2*t,'Invalid dimensions');
trim=rn/tan(th/2);
x=L/2-g.gap_mm/2+trim-rn;
y=a+(x-t)*tan(th);
assert(x>t && x<L/2 && y<R,'Nose geometry does not fit');
P=[0 0;0 a;x a;t y;t R;L-t R;L-t y;L-x a;L a;L 0];
rad=[0 0 rn g.root_radius_mm g.wall_radius_mm g.wall_radius_mm g.root_radius_mm rn 0 0];
end
n=size(P,1); A=P; B=P; centers=nan(n,2); signs=zeros(n,1);
for i=1:n
 if rad(i)==0, continue; end
 u=P(i,:)-P(mod(i-2,n)+1,:); u=u/norm(u);
 w=P(mod(i,n)+1,:)-P(i,:); w=w/norm(w);
 turn=acos(max(-1,min(1,dot(u,w)))); d=rad(i)*tan(turn/2);
 A(i,:)=P(i,:)-d*u; B(i,:)=P(i,:)+d*w;
 signs(i)=sign(u(1)*w(2)-u(2)*w(1));
 centers(i,:)=A(i,:)+signs(i)*rad(i)*[-u(2) u(1)];
end
for i=1:n
 j=mod(i,n)+1;
 assert(dot(A(j,:)-B(i,:),P(j,:)-P(i,:))>1e-8,'Fillets overlap: change radii/gap/angle');
end
% Rows: endpoint z,r; nt (1=line,4=CCW,5=CW); radius.
nodes=[P(1,:) 1 0]; outline=P(1,:);
for i=2:n
 nodes(end+1,:)=[A(i,:) 1 0]; outline(end+1,:)=A(i,:); %#ok<AGROW>
 if rad(i)>0
  nt=4; if signs(i)<0, nt=5; end
  nodes(end+1,:)=[B(i,:) nt rad(i)]; %#ok<AGROW>
  q=centers(i,:); s=atan2(A(i,2)-q(2),A(i,1)-q(1));
  e=atan2(B(i,2)-q(2),B(i,1)-q(1));
  delta=mod(signs(i)*(e-s),2*pi)*signs(i);
  ang=linspace(s,s+delta,65)';
  outline=[outline;q+rad(i)*[cos(ang) sin(ang)]]; %#ok<AGROW>
 end
end
nodes(end+1,:)=[P(1,:) 1 0]; outline(end+1,:)=P(1,:);
geo.nodes=nodes; geo.outline_mm=outline;
geo.geometry=g; geo.shape=shape; geo.boundary='Full cell; artificial PEC end caps at z=0,L; regular axis r=0';
geo.note='No coupling slots. Closed-end isolated prototype, not an A-C-A model.';
end
