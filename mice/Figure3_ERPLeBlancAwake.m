env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
Areas={'Visual'};% ,'Visual','PPC'AUD
nameprocesfile='Process_EXPdgStatic.mat';% 'Process_PreCHIRP_0100.mat'
typeDATAperiod='DATAperiods3Hz';%%  7_5 12_5 6 12 20 40 80 25 50 CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
typeAUD=typeDATAperiod(12:end);
freqAud=str2double(typeDATAperiod(12));
timeRef='timeline';
SmoothWin=1;
tpv=1;
%awake

group.wtMale=[{'SYN046-06'},{'SYN049-04'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},];%
group.wtFemES=[{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN062-08'},{'SYN069-03'}];%
group.htMale=[{'SYN057-03'},{'SYN053-04'},{'SYN048-03'},{'SYN063-07'},{'SYN064-04'}];
group.htFemES=[{'SYN051-04'},{'SYN061-05'},{'SYN066-04'},{'SYN067-04'},{'SYN068-03'},{'SYN070-03'}];%

ID='Male_Female';%'Colinergic';%'Male_Female';%'SexesMerged' 'Male_Female' ;%CHANGE!%%'FemalesHETE2''SexesMerged'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% group.wt=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'}];%
% group.het=[{'SYN061-05'},{'SYN057-03'},{'SYN053-04'},{'SYN048-03'},{'SYN063-07'},{'SYN064-04'},{'SYN051-04'},{'SYN066-04'},{'SYN067-04'},{'SYN068-03'},{'SYN070-03'}];

% group.het=[{'SYN063-07'},{'SYN064-04'},{'SYN066-04'},{'SYN067-04'},{'SYN065-03'},{'SYN071-06'},{'SYN072-05'},{'SYN074-06'}];%;%];,{'SYN061-03'},{'SYN061-05'}
% group.hetC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN067-14'},{'SYN065-09'},{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN061-10'},{'SYN061-12'}
% group.wt=[{'SYN062-08'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'},{'SYN052-02'},{'SYN049-04'}];%

% group.hetV=[{'SYN071-10'},{'SYN072-05'},{'SYN074-10'}];%;%];,{'SYN061-03'}
% group.hetC=[{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN061-10'}
% group.wt=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'}];%

xlima=[-0.1 0.5];

fn=fieldnames(group);
basedir=matDi(1).folder;
setnames=fn;
fs=2000;
ChaStr='L4';
ChaStr2='L5'; %if there is no channel 5 look for channel 4

fSamplingRate = 2000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks FirstPeaks
timeRefP1=[-0.2,0];%[-0.2, 0];
% band filters
fTroughBand = [0,15]; % strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,3]; % very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.08; % nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,15]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,150]; % soft filter (Hz), for precise detection of peaks and troughs
fMinPeakDistance = ceil(50 * fSamplingRate / 1000);% 200 millisec -> samples
fSampleWindowTrough = ceil(10 * fSamplingRate / 1000); % 150 research of local extremas can't overlap on fMinPeakDistance or it may crash the script)
fSampleWindowPeaks = ceil(10 * fSamplingRate / 1000); % 150research of local extremas can't overlap on fMinPeakDistance or it may crash the script
bl=-0.1;%baseline
for a=1:length(Areas) 
    arCh=Areas{a}(1:3);
    if all(arCh=='HIP')
        ChaStr='Rad';
        ChaStr2='Pyr';
    end
    for g=1:size(fn,1)% each group   
        vfPeriodPzLfp=[];
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k}(1:9);
            %load data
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
            end
            if length(colCh)>1
               colCh =colCh(1);
            end
            if all(arCh=='Vis') && all(animal(1:6)=='SYN049')
               colCh =6;
            end
            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            typeAUDSS=typeDATAperiod(end-3:end);
            alltypeAUD=typeAUDSS;
            rejnameVar=strcat('rejected_trials_',typeAUD);
            trial2reject=Data.(rejnameVar);
            for h=1:50%length(DatArea{5,2}.(typeDATAperiod))
              pera=[Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}'];                   
%             if any(h==trial2reject)
%                 continue
%             end
            startDta=find(Data.timeline==-500);
            endDta=find(Data.timeline==1500);
            TrialAll{1,h}=pera(startDta:endDta);
            timeinSec=(Data.(timeRef))./1000;   %(Data.timelineLF)./1000;         
            TimeAll{1,h}= timeinSec(startDta:endDta);   
                clear pera
            end
            clear Data
            IdxTrial=find(~cellfun(@isempty,TrialAll));
            dataFT.time=TimeAll(IdxTrial);
            dataFT.trial=TrialAll(IdxTrial);         
            dataFT.label=chInfo;
            dataFT.fsample=fs;
             %% ERP
                           
            cfg                = [];
            cfg.bpfilter       = 'yes';
            cfg.bpfreq         = [1 40];
            cfg.detrend        = 'no';     % removing linear trends
            cfg.baselinewindow = [bl 0];  % using the mean activity in this window

            data_EEG_filt = ft_preprocessing(cfg, dataFT);
            cfg = [];
            cfg.channel='all';
            cfg.trials='all';
            cfg.keeptrials='yes';
            [timelock] = ft_timelockanalysis(cfg, data_EEG_filt);

            cfg=[];
            cfg.channel      = 'all';
            cfg.baseline=[bl 0];
            [timelockBL] = ft_timelockbaseline(cfg, timelock);

            vtPeriodTimeline=timelockBL.time;  
            Correctedtrials=squeeze(timelockBL.trial);
            AverageTrials=mean(Correctedtrials,1);
            vfPeriodPzLfp=smooth(AverageTrials,SmoothWin,'moving');   

            idx0=find(vtPeriodTimeline==0);
            fStd  = std(vfPeriodPzLfp(1:idx0));
            ersp(:,k)=vfPeriodPzLfp; %#ok<SAGROW>
            [vfProminence,vtLeftPeaks,vtRightPeaks,vfLeftPeaks,vfRightPeaks,...
            vfTroughFiltered,vfFineFiltered,vfPeakFiltered,vfRunMean,vfMinThr,...
            vfTrough,vtTrough]=peakdetectERP(vfPeriodPzLfp,vtPeriodTimeline,...
            fSamplingRate,fLocalExtremaBand,bAmplitudeMethod,fTroughBand,...
            fMinPeakDistance,fSampleWindowTrough,fTroughThrBand,fThrStdMult,...
            fStd,fPeaksBand,fSampleWindowPeaks,fThrAmpFactor,timeRefP1);
            if (bPlotRuns)
            strTitle = [animal ' peaks' typeAUDSS];
            plotParams = diParams(strTitle);
            plotParams.colorAutoIncrement = 0;
            plotParams.ScatterMarker =  '*';
            plotParams.ScatterMarkerArea = 100;
            plotParams.colorStartIndex = 1;
            %[~,plotParams] = diScatter({vtAllPeaks}, {vfPeakFiltered(find(vtAllPeaks))}, plotParams);
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfTroughFiltered}, plotParams); % strongly filtered for trough
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfPeakFiltered}, plotParams); % strongly filtered for peaks
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfRunMean}, plotParams); % extremely filtered for min threshold
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfMinThr}, plotParams); % extremely filtered for min threshold

            plotParams.colorStartIndex = 4;
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfPeriodPzLfp}, plotParams); % original signal
            plotParams.colorStartIndex = 0;
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfFineFiltered}, plotParams); % less filtered for fine tuned extremas
            plotParams.colorStartIndex = 2;
            [~,plotParams] = diScatter({vtTrough}, {vfTrough}, plotParams); % troughs
            [~,plotParams] = diScatter({vtLeftPeaks,vtRightPeaks}, {vfLeftPeaks,vfRightPeaks}, plotParams); % peaks
            plotParams.colorStartIndex = 3;
            vfYProm = horzcat(vfTrough,vfTrough+vfProminence);
            figPa = diPlotVertBar(vtTrough, vfYProm, plotParams);
            ioFileSave([env.outputDir, ID, '/',typeAUD,'/',fn{g},animal,Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, ID, '/',typeAUD,'/', fn{g},animal,Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, ID, '/',typeAUD,'/', fn{g},animal,Areas{a},'Ctx.eps'],'epsc')   
%                 pause % appuyer sur une touche pour continuer
            end
            if ~(bPlotRuns)
                %figure; plot per animal      
            subplot(1,length(typeDATAperiod),s)
            hp=plot(vtPeriodTimeline, vfPeriodPzLfp(:,1)); hold on       
            xlim(xlima) ; 
            title(strcat(animal, fn{g}, Areas{a}, typeAUD ,'-S' ))
            xlabel('Time')
            ylabel('Amplitude (db)')
            end
            Alldates=vtTrough(vtTrough>0.01);%0.08 for P1    0.01 for N1
            AllProm=vfProminence(vtTrough>0.01);%0.08 for P1    0.01 for N1
            FirstERPdate(k,:)=Alldates(1);
            FirstProm(k,:)=AllProm(1);
                
            close
            clear F freq dataFT TimeAll TrialAll trial2reject colCh1 colCh vfPeriodPzLfp AverageTrials AllProm Alldates vtTrough vfProminence     
        end
        FirstERPdateG{:,g}=FirstERPdate;
        FirstPromG{:,g}=FirstProm;
        VisALL{g,1}=ersp;
        MAA(:,g)=mean(ersp,2);
        SAA(:,g)=std(ersp')/sqrt(size(ersp,2));
        %figure; plot per animal  
        figPa=figure;
            for fo=1:size(ersp,2)               
                hp=plot(vtPeriodTimeline, ersp(:,fo)); hold on       
                xlim([-0.01 0.5]) ; 
                title(strcat('DG',typeAUD,Areas{a},'Hz-All subjects',fn{g}))
                xlabel('Time')
                ylabel('Power')        
            end
            legend(group.(fn{g}))
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/',fn{g},'LB',Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',fn{g},'LB',Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',fn{g},'LB',Areas{a},'Ctx.eps'],'epsc')
        clear ersp FirstERPdate FirstProm
    end  
    C={'b','r','c',[0 0.447 0.741],[1 0.5 0.7],[1 0.35 0.4],[0.9 0.2 0.5],'m'};%,[0 0.550 0.700]
    %% mean Aud-Aud Cortex
    fig2=figure;
    for ff=1:numel(fn)
        h1(2*ff-1)=plot(vtPeriodTimeline, MAA(:,ff),'color',C{ff},'LineWidth',2); hold on
        plot(vtPeriodTimeline, MAA(:,ff)+SAA(:,ff),':','color',C{ff}); hold on
        plot(vtPeriodTimeline, MAA(:,ff)-SAA(:,ff),':','color',C{ff}); hold on
        xlim([xlima]) ; 
        title(strcat('Mean and std A1-VEP ',typeAUD,'-',Areas{a}))
        xlabel('Time')
        ylabel('Power')
    end
    groupe1=[VisALL{1,1}(:,:)'];%
    groupe2=[VisALL{2,1}(:,:)'];%
    groupe3=[VisALL{3,1}(:,:)'];%
    [tscorep,~] = indepTtest(groupe1,groupe3,0,1);  %pairedTtest  indepTtest
    dofp=size(groupe1,1) + size(groupe3,1)-2;    
      tpvaluep=PlotTtestLine(tscorep,dofp,tpv);%plot and save figures
    IdxStp=find (tpvaluep);
    valsp = zeros(length(vtPeriodTimeline),1);
    valsp(IdxStp) =min(ylim);
    ha=bar(vtPeriodTimeline,valsp','FaceColor','b','EdgeAlpha',0);
    ha.FaceAlpha = 0.2;
    
    [tscore,~] = pairedTtest(groupe1,groupe2,0,1);   %pairedTtest  indepTtest
    dof=size(groupe1,1) + size(groupe2,1)-1;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    IdxSt=find (tpvalue);
    vals = zeros(length(vtPeriodTimeline),1);
    vals(IdxSt) =min(ylim);
    
    h=bar(vtPeriodTimeline,vals','FaceColor','k','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;

% legend([h1(1),h1(3),h1(5),h1(7),h1(9),h1(11),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},fn{5},fn{6},'wt-het','het-hetK')%,h1(5),fn{3}
    legend([h1(1),h1(3),h1(5),h(1),ha(1)],fn{1},fn{2},fn{3},'het-hetC','wt-het')%,,h1(5)fn{3},h1(5),h1(7),fn{3},fn{4}
    ioFileSave([env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.fig'],fig2);
    saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.png'],'png')
    saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.pdf'],'pdf')
    clear h1
    fg=figure; 
    for sg=1:length(FirstPromG)  
        
        meanP=mean(FirstPromG{1,sg});
        steP=std(FirstPromG{1,sg})/sqrt(size(FirstPromG{1,sg},2));           
        bar(sg,meanP,'FaceColor',C{sg});hold on    
        errorbar(sg, meanP,steP,'ok');hold on      
        for l=1:size(FirstPromG{1,sg},2)
            scatter(sg*ones(size(FirstPromG{1,sg}(:,l),1),1),FirstPromG{1,sg}(:,l),'k','filled');hold on      
        end
        set(gca,'XDir','normal','YDIR','normal');
        ylabel('Amplitude (db)');
        title([fn{sg} 'mean ERP amplitude' Areas{a}]);
        hold on;
        ylim([0 300])
        ax=gca;
        ax.YLabel.String = 'Amplitude';
        ax.XTick=[1: length(FirstPromG)];
        ax.XTickLabel=fn;
                 
    end
    namef1=[ 'ERP mean bars' typeAUD Areas{a} 'Ctx'];
    ioFileSave([env.outputDir, ID, '/',typeAUD,'/',namef1,'.fig'],fg);    
    saveas(fg,[env.outputDir, ID, '/',typeAUD,'/',namef1,'.png'],'png')
    saveas(fg,[env.outputDir, ID, '/',typeAUD,'/',namef1,'.pdf'],'pdf')   
    fga=figure; 
    for sg=1:length(FirstERPdateG)         
        meanT=mean(FirstERPdateG{1,sg});
        steT=std(FirstERPdateG{1,sg})/sqrt(size(FirstERPdateG{1,sg},2));           
        bar(sg,meanT,'FaceColor',C{sg});hold on    
        errorbar(sg, meanT,steT,'ok');hold on      
        for l=1:size(FirstERPdateG{1,sg},2)
            scatter(sg*ones(size(FirstERPdateG{1,sg}(:,l),1),1),FirstERPdateG{1,sg}(:,l),'k','filled');hold on      
        end
        set(gca,'XDir','normal','YDIR','normal');
        ylabel('Amplitude (db)');
        title([Areas{a} 'mean ERP delay']);
        hold on;
%         ylim([0 0.3])
        ax=gca;
        ax.YLabel.String = 'time(s)';
        ax.XTick=[1: length(FirstERPdateG)];
        ax.XTickLabel=fn;
                 
    end
    namef1=[ 'ERP time mean bars' typeAUD Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID, '/',typeAUD,'/',namef1,'.fig'],fga);    
    saveas(fga,[env.outputDir,ID, '/',typeAUD,'/',namef1,'.png'],'png')
    saveas(fga,[env.outputDir,ID, '/',typeAUD,'/',namef1,'.pdf'],'pdf')   

%plot manual detection ManualDetection
    %load manual deection
    ManualDetection=xlsread (strcat(env.inputDir,'VisualERP_manualDetection\ManualDetectionSYN_visual'));

    fga=figure; 
    group1Amp= ManualDetection(1:length(group.(fn{1}))); 
    group2Amp=ManualDetection(length(group.(fn{1}))+1:length(group.(fn{1}))+length(group.(fn{2}))); 
    if length(fn)>2
        group3Amp=ManualDetection(length(group.(fn{1}))+ length(group.(fn{2}))+1:length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3}))); 
        group4Amp=ManualDetection(length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3}))+1:length(ManualDetection)); 
        all={group1Amp',group2Amp',group3Amp',group4Amp'};
    elseif length(fn)==2
        all={group1Amp',group2Amp'};
    end
    
    for m=1:length(fn)       
        meana(m)=mean(all{1,m});
        ste(m)=std(all{1,m})/sqrt(length(all{1,m}));    
        [hfm,pfm(m),ksstatfm,cvfm(m)] = kstest(all{1,m});%normality test
    end
    bar(1:length(fn),meana);hold on    
    errorbar(1:length(fn), meana,ste,'ok');hold on      
    g2=[];
    for l=1:length(fn)
        scatter(l*ones(size(all{1,l},1),1),all{1,l},'k','filled');hold on  
%         %exctract the gender Id of eah group
%         G    = cell(1, length(group.(fn{l})));
%         G(:) = {fn{l}(3:4)};
%         g2 = [g2,G];
    end
    set(gca,'XDir','normal','YDIR','normal');
    ylabel('Amplitude (db)');
    title([Areas{a} 'Amplitude (db)']);    hold on;
    ax=gca;
    ax.YLabel.String = 'time(s)';
    ax.XTick=[1: length(FirstERPdateG)];
    ax.XTickLabel=fn;

    namef1=[ 'ERP P2 Amplitude mean bars' typeAUD Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID, filesep,typeAUD,filesep,namef1,'.fig'],fga);    
    saveas(fga,[env.outputDir,ID, filesep,typeAUD,filesep,namef1,'.png'],'png')
    saveas(fga,[env.outputDir,ID, filesep,typeAUD,filesep,namef1,'.pdf'],'pdf')   
            
    if length(fn)>2
        %create anovan
        Ya=[group1Amp,group2Amp,group3Amp,group4Amp]';
        g0=[ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);3*ones(length(group.(fn{3})),1);4*ones(length(group.(fn{4})),1)]; 
        g1 = [ones(length(group.(fn{1})),1);ones(length(group.(fn{2})),1);2*ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
        g2 = [ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
   
        %2 waysanovan        
     [pA,tblA,statsA] = anovan(Ya,{g1,g2},'model',2,'varnames',{'genotype','sex'});
     [comparison,means,hs,gnames] = multcompare(statsA,'Dimension',[1 2],'CType','lsd');   
         %1 way anovan        
     [pAa,tblAa,statsAa] = anovan(Ya,g0);
     [comparisona,meansa,ha,gnamesa] = multcompare(statsAa,'CType','lsd');   
    end
        
    [h,p(a),ci,stats(a)] = ttest2(group1Amp,group2Amp);%t student
    [pMW,hMW,statsMW] = ranksum(group1Amp,group3Amp,'method','approximate');%mann whitney /ranksum
    [pMWf,hMWf,statsMWf] = ranksum(group2Amp,group4Amp,'method','approximate');%mann whitney /ranksum
    

end
