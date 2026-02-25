env = envInit();
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'Visual'};%,'Visual','PPC' AUD
nameprocesfile='_Process_EXPdg*.mat';% 'Process_PreCHIRP_0100.mat'
typeDATAperiod=['DATAperiods3Hz'];%{'DATAperiods1Hz'},% CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods3Hz{'DATAperiods10Hz'}
Indexhz = strfind(typeDATAperiod,'Hz');
typeAUD=typeDATAperiod(12:Indexhz-1);
freqAud=str2double(typeDATAperiod(12));
timeRef='timeline';
log=0;%1 if you want log scale

xlimits=[-100 800];
ylimits=[4 100];
T1=[0 800];
WantFreq1=[4 12];
trueFreq1=num2str(WantFreq1);
WantFreq2=[40 100];
trueFreq2=num2str(WantFreq2);
WantFreq3=[14 28];
trueFreq3=num2str(WantFreq3);
cax=[-1 0.7];

%awake
Nt='all';%CHANGE!%%'FemalesHETE2'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

group.wt=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'}];%
group.het=[{'SYN051-05'},{'SYN066-03'},{'SYN067-03'},{'SYN061-05'},{'SYN057-03'},{'SYN053-04'},{'SYN048-03'},{'SYN063-07'},{'SYN064-04'},{'SYN068-03'},{'SYN070-03'}];

fn=fieldnames(group);
fs=2000;
ChaStr='L4';
ChaStr2='L5'; %if there is no channel 5 look for channel 4

%params for tfs
winsize=700;
bl=[-500 0];
cycles=[2 0.5];
timesout=400;

for a=1:length(Areas) 
    for g=1:size(fn,1)% each group          
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k}(1:9);
            matD = dir(strcat(matDi(1).folder,filesep,animal,filesep,'**',filesep,group.(fn{g}){1,k},'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            St=5;    %type of stimuli          
            DatArea=Data.(Areas{a});
            cellfind = @(string)(@(cell_contents)(strcmp(string,cell_contents)));
            ChIsL=cellfun(cellfind(ChaStr),DatArea);
            [rowCh,colCh]=find(double(ChIsL));
            if isempty(colCh)
                ChIsL=cellfun(cellfind(ChaStr2),DatArea);
                [rowCh,colCh]=find(double(ChIsL));
                fch=ChaStr2;
            else
                fch=ChaStr;
            end
            if length(colCh)>1
               colCh =colCh(1);
            end
            if all(animal(1:6)=='SYN049')
               colCh =6;
            end

            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            %SPECTROGRAM EEGLAB            
            ChsStr=num2str(Data.(Areas{a}){2,colCh});    
            rejectT=Data.(['rejected_trials_' typeAUD 'Hz']);
            allData=cell2mat(Data.(Areas{a}){St,colCh}.(typeDATAperiod));
            timeAll=Data.timeline;
            allData(:,rejectT)=[];
            % Compute a time-frequency decomposition for every electrode

            figTFS=figure;% ('visible','off')
            tit=strcat('TFS - ',animal,'-Ch',ChsStr,Areas{a},'Ctx','Flicker',typeAUD,'Hz');
            [ers,itcC,powbase,tim1,freq1,erspboot,itcboot,tfdata] = newtimef(allData, size(allData,1), [timeAll(1) timeAll(end)], fs, cycles,...  % cycles=[2 0.5]
                'winsize',winsize,'plotitc','on','nfreqs',100,'timesout',timesout,'baseline', bl,'plotphasesign','off','maxfreq',100,'plotersp','on',...
                'alpha' , 0.05,'pcontour','on','title', tit);%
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
            freqs(k,:)=freq1;
            times(k,:)=tim1;
            ersp(k,:,:)=ers;
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/', ID fn{g},animal,'_TFSitpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},typeAUD,date,'.png'],figTFS);   
%             pause
            
            close all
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
        ylim(ylimits)
        ylabel('Frequences (Hz)');
        xlabel('Temps (ms)');
        title(['TFS mean - SS' typeAUD fn{g} Areas{a} 'Ctx']);
        hold on;
        line([0;0],[0;100],[5,5],'linestyle','--','color','r');
        colorbar;
        colormap(jet);
        caxis(cax)
        namef1=[ ID '/' typeAUD '/' fn{g} 'TFS-ITC mean - SS' typeAUD '-' Areas{a}];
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
            scatter(gm*eachGS,ersFraqWAll{gm,1},'ok');hold on      
        end
    end
    title(strcat('mean power at', trueFreq1))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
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
            scatter(gm*eachGS,ersFraqWAll2{gm,1},'ok');hold on      
        end
    end
    title(strcat('mean power at', trueFreq2))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=[ ID '/' typeAUD '/Mean bars' trueFreq2 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf2);    
    saveas(figMf2,[env.outputDir,namef1,'.pdf'],'pdf')  
    %band 3
    figMf3=figure;
    for gm=1:length(ersFraqWAll3)
        eachGS=ones(length(ersFraqWAll3{gm,1}),1);   
        mean2=mean(ersFraqWAll3{gm,1});
        ste2=std(ersFraqWAll3{gm,1})/sqrt(length(ersFraqWAll3{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll3{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll3{gm,1},'ok');hold on      
        end
    end
    title(strcat('mean power at', trueFreq3))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=[ ID '/' typeAUD '/Mean bars' trueFreq3 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf3);    
    saveas(figMf3,[env.outputDir,namef1,'.pdf'],'pdf')  

    % GROUPE1 - GORUPE2 -> Pour le teste t

    titlestr=[ID '/' typeAUD '/' 'VisualStim' typeAUD 'Hz - ' Areas{a} 'Ctx-Ttest'];

    dof=length(group.(fn{1})) + length(group.(fn{2})); %degrees of freedom 
    [tscore,~] = indepTtest(erspAll{2,:,:},erspAll{1,:,:},0,1);    
    PlotTtestTFS(tscore,times(1,:),freqs(1,:),dof,fn{2},fn{1},titlestr,env,xlimits,ylimits,log);%plot and save figures
    
    [statWTHet] = get_PAC_stats_Independent_Maria(erspAll{2,:,:},erspAll{1,:,:},times(1,:),freqs(1,:),length(group.(fn{2})),length(group.(fn{1})));
    fig2=make_smoothed_comodulograms(statWTHet, times(1,:),freqs(1,:));
    namef1=['Stat_HETstimvsWTstim_CHBD',Areas{1}];
    xlim([xlimits])
    line([0;0],[0;100],[5,5],'linestyle','--','color','r');
    ioFileSave([env.outputDir, ID, '/', typeAUD, '/',filesep,namef1,'.png'],fig2);    
    saveas(fig2,[env.outputDir,ID, '/', typeAUD, '/',filesep,namef1,'.pdf'],'pdf')

    [hk,pk,ksstatk,cvk(a)] = kstest(ersFraqWAll{1,1});%normality test
    [h2k,p2k,ksstat2k,cv2k(a)] = kstest(ersFraqWAll{2,1});%normality test
    [h,p,ci,stats] = ttest2(ersFraqWAll{1,1},ersFraqWAll{2,1});%t student
    [pMW,hMW,statsMW] = ranksum(ersFraqWAll{1,1},ersFraqWAll{2,1});%mann whitney /ranksum
    
    DataToSave.tfs=erspAll;
    DataToSave.TimeLine=times(1,:);
    DataToSave.Frequencies=freqs(1,:);
    DataToSave.Parameters={'winsize', winsize; 'timesout',timesout; 'baseline',bl; 'cycles',cycles;'groupsID',fn };
    ioFileSave([env.outputDir, ID '/' typeAUD '/' 'PACresultsPACMEG', Areas{a},Areas{a},'.mat'], DataToSave);

end
