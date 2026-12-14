function sf_json(path,value)
fid=fopen(path,'w','n','UTF-8'); assert(fid>0,'Cannot write JSON');
cleanup=onCleanup(@()fclose(fid));
fprintf(fid,'%s\n',jsonencode(value,'PrettyPrint',true));
end
