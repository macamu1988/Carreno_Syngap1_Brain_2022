env = envInit();
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'AUD'};%,'Visual','PPC' AUD

typeAUD='10KHz';
% % %awake
% % % % % %For 5Hz: {'SYN055-02'} {'SYN056-06'}{'SYN049-05'}
% % % % % %For 10Hz:{'SYN055-05'}{'SYN056-01'} {'SYN049-01'}
% group.wtMale=[{'SYN052-02'},{'SYN054-02'},{'SYN056-01'},{'SYN046-03'},{'SYN049-05'}];%
% % group.wtMaleE=[{'SYN052-05'},{'SYN054-07'},{'SYN056-05'}];%
% % group.wtMaleK=[{'SYN052-06'},{'SYN054-09'},{'SYN056-07'}];%,(
% group.hetMale=[{'SYN055-02'},{'SYN057-02'},{'SYN048-06'}];
% % group.hetMaleE=[{'SYN055-06'},{'SYN057-06'}];%;{'SYN048-06'},
% % group.hetMaleK=[{'SYN055-08'},{'SYN057-08'}];%{'SYN048-07'},
% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-01'},{'SYN049-05'},{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'},{'SYN058-06'},{'SYN046-09'}];%
% group.het=[{'SYN064-01'},{'SYN055-05'},{'SYN057-01'},{'SYN048-06'},{'SYN063-03'},{'SYN051-02'},{'SYN066-05'},{'SYN067-05'},{'SYN070-12'},{'SYN061-03'},{'SYN068-05'}];%

group.het=[{'SYN063-03'},{'SYN064-06'},{'SYN066-05'},{'SYN067-05'},{'SYN065-08'},{'SYN071-10'},{'SYN072-10'},{'SYN074-10'}];%;%];,{'SYN061-03'}
group.hetC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN067-13'},{'SYN065-09'},{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN061-10'}
group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-04'},{'SYN050-01'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'}];%,{'SYN059-02'}

fn=fieldnames(group);

log=0;%1 if you want log scale
if length(fn)==2 && fn{1,1}(end)=='t'
   gender='all'; 
elseif length(fn)==2 && fn{1,1}(end)=='S'
   gender='female'; 
elseif length(fn)==2 && fn{1,1}(end)=='e'
   gender='male';    
elseif length(fn)==4 && fn{1,1}(end)=='S'
   gender='FemaleMale'; 
elseif length(fn)==3 && fn{2,1}(end)=='C'
   gender='allCholi'; 
end

fs=2000;
ChaStr='L5';
xlimits=[-100 800];
ylimits=[6 100];

%params for tfs
winsize=700;
bl=[-500 0];
cycles=[2 0.5];
timesout=400;

T1=[50,550];
WantFreq1=[4 12];
trueFreq1=num2str(WantFreq1);
WantFreq2=[35 100];
trueFreq2=num2str(WantFreq2);
WantFreq3=[14 28];
trueFreq3=num2str(WantFreq3);

cax=[-1 1];
timeRef='timeline';
for a=1:length(Areas) 
    for g=1:size(fn,1)% each group          
        for k=1:length(group.(fn{g})) %each animal 
            animalrec=group.(fn{g}){k}(1:9);
            animal=group.(fn{g}){1,k}(1:6);
            if all(typeAUD(1:2)=='5K')
                nameprocesfile='_Process_PT.mat';% 
                typeDATAperiod=['DATAperiods5KHz'];
                typeAUDSS=typeDATAperiod(12:end);%'S1';;
                if all(animal=='SYN048')||all(animal=='SYN052')||all(animal=='SYN049')...
                        ||all(animal=='SYN057') ||all(animal=='SYN059') ||all(animal=='SYN058')%
                    nameprocesfile='_Process_Oddball.mat';%  
                    typeDATAperiod=['DATAperiodsS1'];
                    typeAUDSS='S1';
                end
            end

            if all(typeAUD(1:2)=='10')
                nameprocesfile='_Process_PT.mat';% 
                typeDATAperiod=['DATAperiods10KHz'];
                typeAUDSS=typeDATAperiod(12:end);%
            end          
            
            matD = dir(strcat(matDi(1).folder,filesep,animalrec,filesep,'**',filesep,group.(fn{g}){1,k},'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            St=5;    %type of stimuli          
            DatArea=Data.(Areas{a});
            cellfind = @(string)(@(cell_contents)(strcmp(string,cell_contents)));
            ChIsL=cellfun(cellfind(ChaStr),DatArea);
            [rowCh,colCh]=find(double(ChIsL));          
            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            %SPECTROGRAM EEGLAB            
            ChsStr=num2str(Data.(Areas{a}){2,colCh});    
            rejnameVar=strcat('rejected_trials_',typeAUDSS);
            trial2reject=Data.(rejnameVar);

            startDta=find(Data.timeline==-500);
            endDta=find(Data.timeline==1500);
            allData1=cell2mat(Data.(Areas{a}){St,colCh}.(typeDATAperiod));
            allData=allData1(startDta:endDta,:);
            timeAll=Data.timeline(startDta:endDta);
            
            allData(:,trial2reject)=[];
            % Compute a time-frequency decomposition for every electrode

            figTFS=figure;% ('visible','off')
            tit=strcat('TFS - ',ID, fn{g},animal,'-Ch',ChsStr,Areas{a},'Ctx','Puretone',typeAUDSS,'Hz');
            [ers,itcC,powbase,tim1,freq1,erspboot,itcboot,tfdata] = newtimef(allData, size(allData,1), [timeAll(1) timeAll(end)], fs, cycles,...  % cycles=[2 0.5]
                'plotitc','on','winsize',winsize,'nfreqs',100,'timesout',timesout,'baseline', bl,'plotphasesign','off','maxfreq',100,'plotersp','on',...
                'alpha' , 0.05,'pcontour','on','title', tit);%,'cycleinc','log'
            [Mt1,It1]=min(abs(tim1 - (T1(1))));
            [Mt2,It2]=min(abs(tim1 - (T1(2))));
            [Mf1,If1]=min(abs(freq1 - (WantFreq1(1))));
            [Mf2,If2]=min(abs(freq1 - (WantFreq1(2))));
            [Mf1a,If1a]=min(abs(freq1 - (WantFreq2(1))));
            [Mf2a,If2a]=min(abs(freq1 - (WantFreq2(2))));
            [Mf1b,If1b]=min(abs(freq1 - (WantFreq3(1))));
            [Mf2b,If2b]=min(abs(freq1 - (WantFreq3(2))));
            freaqW=nanmean(ers(If1:If2,It1:It2));
            freaqWa=nanmean(ers(If1a:If2a,It1:It2));
            freaqWb=nanmean(ers(If1b:If2b,It1:It2));
            ersFraqW(k,:)=nanmean(freaqW);
            ersFraqWa(k,:)=nanmean(freaqWa);
            ersFraqWb(k,:)=nanmean(freaqWb);
            ersFraqW(k,:)=nanmean(freaqW);
            freqs(k,:)=freq1;
            times(k,:)=tim1;
            ersp(k,:,:)=ers;
            ioFileSave([env.outputDir, ID, '/', typeAUD ,'/', fn{g}, animal,'_TFSitpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},'.png'],figTFS);   
            close
        end        
        erspAll{g,:,:}=ersp;   
        ersFraqWAll{g,:}=ersFraqW;
        ersFraqWAll2{g,:}=ersFraqWa;
        ersFraqWAll3{g,:}=ersFraqWb;

        meanersp=mean(ersp,1);
        rmean=reshape(meanersp, [length(freqs), length(times)]);
        figmean=figure;
        imagesc(times(1,:),freqs(1,:),rmean);
        set(gca,'XDir','normal','YDIR','normal');
        xlim(xlimits)
%         ylim(ylimits)
        ylabel('Frequences (Hz)');
        xlabel('Time (ms)');
        title(['TFS mean - PT' fn{g} Areas{a} 'Ctx']);
        hold on;
        line([0;0],[0;100],[5,5],'linestyle','--','color','k');
        colorbar;
        colormap(jet);
        caxis(cax)
        namef1=[ ID '/' typeAUD '/' fn{g} 'TFS-ITC mean - PT-' Areas{a}];
        ioFileSave([env.outputDir,namef1,'.png'],figmean);    
        saveas(figmean,[env.outputDir,namef1,'.pdf'],'pdf')
        clear ersp
    end  
    C={'b','r',[0 0.447 0.741],'m',[1 0.4 0.6],'g'};
    %band1 
    figMf=figure;
    for gm=1:length(ersFraqWAll)
        eachGS=ones(length(ersFraqWAll{gm,1}),1);   
        mean2=mean(ersFraqWAll{gm,1});
        ste2=std(ersFraqWAll{gm,1})/sqrt(length(ersFraqWAll{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq1))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%
    namef1=[ ID '/' typeAUD '/' 'Mean bars ' trueFreq1 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf);    
    saveas(figMf,[env.outputDir,namef1,'.pdf'],'pdf')  
    %band 2
    figMf2=figure;
    for gm=1:length(ersFraqWAll2)
        eachGS=ones(length(ersFraqWAll2{gm,1}),1);   
        mean2=mean(ersFraqWAll2{gm,1});
        ste2=std(ersFraqWAll2{gm,1})/sqrt(length(ersFraqWAll2{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll2{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll2{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq2))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=[ ID '/' typeAUD '/','Mean bars' trueFreq2 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf2);    
    saveas(figMf2,[env.outputDir,namef1,'.pdf'],'pdf')  
    [h,p,ci,stats] = ttest2(ersFraqWAll2{1,1},ersFraqWAll2{2,1});
    %band 3
    figMf3=figure;
    for gm=1:length(ersFraqWAll3)
        eachGS=ones(length(ersFraqWAll3{gm,1}),1);   
        mean2=mean(ersFraqWAll3{gm,1});
        ste2=std(ersFraqWAll3{gm,1})/sqrt(length(ersFraqWAll3{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll3{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll3{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq3))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=[ ID ,'/', typeAUD, '/','Mean bars' trueFreq3 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf3);    
    saveas(figMf3,[env.outputDir,namef1,'.pdf'],'pdf')      
%     [ha,pa,cia,statsa]=ttest(ersFraqWAll{2,1},ersFraqWAll{3,1});
%     [hb,pb,cib,statsb]=ttest2(ersFraqWAll{1,1},ersFraqWAll{2,1});
    
    % stats
    % GROUPE1 - GORUPE2 -> Pour le teste t
    group1=1;
    group2=2;
    titlestr=[ ID '/' typeAUD '/' 'Aud' 'Hz - ' typeAUD  Areas{a} 'Ctx-Ttest'];
    figure
    [tscore,dof] = indepTtest(erspAll{group2,:,:},erspAll{group1,:,:},0,1);   
    PlotTtestTFS(tscore,times(1,:),freqs(1,:),dof(end),fn{group1},fn{group2},titlestr,env,xlimits,ylimits,log);%plot and save figures
        
    [statWTHet] = get_PAC_stats_Independent_Maria(erspAll{2,:,:},erspAll{1,:,:},times(1,:),freqs(1,:),length(group.(fn{2})),length(group.(fn{1})));
    fig2=make_smoothed_comodulograms(statWTHet, times(1,:),freqs(1,:));
    namef1=[ ID, '/',typeAUD,'/','Stat_HETstimvsWTstim_PT',Areas{1}];
    xlim([xlimits])
    title('clusterbased')
    line([0;0],[0;100],[5,5],'linestyle','--','color','r');
    ioFileSave([env.outputDir,namef1,'.png'],fig2);    
    saveas(fig2,[env.outputDir,namef1,'.pdf'],'pdf')

    [hk,pk,ksstatk,cvk(a)] = kstest(ersFraqWAll{1,1});%normality test
    [h2k,p2k,ksstat2k,cv2k(a)] = kstest(ersFraqWAll{2,1});%normality test
    [h,p,ci,stats] = ttest2(ersFraqWAll{1,1},ersFraqWAll{2,1});%t student
    [pMW,hMW,statsMW] = ranksum(ersFraqWAll{1,1},ersFraqWAll{2,1});%mann whitney /ranksum
    
    DataToSave.tfs=erspAll;
    DataToSave.TimeLine=times(1,:);
    DataToSave.Frequencies=freqs(1,:);
    DataToSave.Parameters={'winsize', winsize; 'timesout',timesout; 'baseline',bl; 'cycles',cycles;'groupsID',fn };
    ioFileSave([env.outputDir, '/',ID, '/',typeAUD,'/','TFSresultsPACMEG', Areas{a},'.mat'], DataToSave);


end
