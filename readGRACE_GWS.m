function D = readGrace_xls(wd,cht,iplot,icol)
%OBS: se a BASE DE DADOS DO GRACE APARECER 
%     COM LINHAS DUPLICADAS
%     UTILIZAR ENTAO idec=2;
%
%
% 2 lwe_thickness	
% 3 date	
% 4 Ponto	
% 5 latitude	
% 6 longitude	
% 7 nivel	
% 8 CanopInt_tavg	
% 9 Evap_tavg	
%10 TWS_tavg	
%11 SoilMoist_S_tavg	
%12 SoilMoist_RZ_tavg	
%13 GWS_tavg
idec=1;
cd([wd '\' cht])
[num,txt,raw] = xlsread([cht 'gws.xlsx']);
WL = num(1:idec:end,icol)/10;size(WL);
DY = datenum(txt(2:idec:end,2),'mmm/dd/yy');
size(DY);
D = [DY WL];
cd(wd);
if iplot ==1
    subplot(212)
    plot(DY,WL(:,1),'ok','MarkerSize',2)
    xticks=get(gca,'Xtick');
    set(gca,'xticklabel',datestr(xticks,'mm/yyyy'))
    ylabel('H (cm)');
    title(['GRACE PASS' cht 'N=' num2str(DY)]);
    grid on
end
end

