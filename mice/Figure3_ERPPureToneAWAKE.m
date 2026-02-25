env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'AUD'};%,'Visual','PPC','HIP'

% %awake
%For 5Hz: {'SYN052-03'},{'SYN049-05'} For 10Hz: {'SYN052-04'},{'SYN049-06'}
group.wtM=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-05'}];%
% group.wtMaleE=[{'SYN052-05'},{'SYN054-07'},{'SYN056-05'}];%
% group.wtMaleK=[{'SYN052-06'},{'SYN054-09'},{'SYN056-07'}];%,
group.heM=[{'SYN064-06'},{'SYN055-02'},{'SYN057-01'},{'SYN048-06'},{'SYN063-03'}];%{'SYN053-03'},SYN053 only vis, ppc and hip, NOT AUD!
% group.hetMaleE=[{'SYN055-06'},{'SYN057-06'}];%;{'SYN048-06'},
% group.hetMaleK=[{'SYN055-08'},{'SYN057-08'}];%{'SYN048-07'},
% 

group.wtF=[{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'},{'SYN058-09'}];%;%
group.heF=[{'SYN051-02'},{'SYN066-05'},{'SYN067-10'},{'SYN068-02'},{'SYN070-12'},{'SYN061-04'}];%];%];%

% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-05'},{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'},{'SYN058-09'}];%
% group.het=[{'SYN064-06'},{'SYN055-02'},{'SYN057-01'},{'SYN048-06'},{'SYN063-03'},{'SYN051-02'},{'SYN066-05'},{'SYN067-10'},{'SYN068-02'},{'SYN070-12'},{'SYN061-04'}];%

% group.het=[{'SYN063-03'},{'SYN064-06'},{'SYN067-10'},{'SYN065-08'},{'SYN071-06'},{'SYN072-05'},{'SYN074-01'}];%;%];,{'SYN066-05'},{'SYN061-03'}
% group.hetC=[{'SYN063-08'},{'SYN064-09'},{'SYN067-14'},{'SYN065-09'},{'SYN071-07'},{'SYN072-10'},{'SYN074-07'}];%,{'SYN066-12'},{'SYN061-10'}
% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-05'},{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'}];%
% group.hetV=[{'SYN071-06'},{'SYN072-05'},{'SYN074-01'}];%
% group.hetC=[{'SYN071-07'},{'SYN072-10'},{'SYN074-07'}];%,
% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-04'},{'SYN050-01'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'}];%,{'SYN059-02'}

% group.Ctrl=[{'HIP013-02'},{'HIP015-02'},{'HIP016-02'},{'HIP017-01'}];%-01'
% group.HypV=[{'HIP001-02'},{'HIP002-02'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-02'}];%,
% group.HypLM=[{'HIP012-01'},{'HIP003-01'},{'HIP004-01'},{'HIP005-01'},{'HIP006-01'},{'HIP011-01'},{'HIP014-01'}];%

% group.WTtsc=[{'TSC014-01'},{'TSC001-01'},{'TSC008-01'},{'TSC005-01'},{'TSC004-01'},{'TSC009-01'}];%,
% group.HETtsc=[{'TSC015-01'},{'TSC006-01'},{'TSC011-01'},{'TSC013-01'},{'TSC016-01'},{'TSC018-01'}];%,,{'TSC007-01'},{'TSC019-01'}
% group.KOtsc=[{'TSC010-01'},{'TSC002-01'},{'TSC003-01'}];

pair=0;% 1 if paired samples, 0 if not
CGG=[{'het'}];%  {'wtvshet'}  {'wtFem'},{'hetFem'},{'wtMale'},{'hetMale'}
gender='all';%'Male_Female';%_Choli


typeAUD='5KHz';% 
fn=fieldnames(group);
timeRef='timeline';
SmoothWin2=1;
tpv=1;% pvalue threshold 1=0.05, 2=0.001
fs=2000;
xlima=[-0.1 0.5];
fSamplingRate = 2000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks 'FirstPeaks'
timeRefP1=[0,0];%[-0.2, 0];
% band filters
fTroughBand = [0,35]; % strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,4]; % very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.18; % nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,35]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,130]; % soft filter (Hz), for precise detection of peaks and troughs
fMinPeakDistance = ceil(100 * fSamplingRate / 1000);% millisec -> samples
fSampleWindowTrough = ceil(75 * fSamplingRate / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script)
fSampleWindowPeaks = ceil(75 * fSamplingRate / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script
bl=-0.2;
for a=1:length(Areas) 
    arCh=Areas{a}(1:3);
    if all(arCh=='HIP')
        ChaStr='Rad';
        ChaStr2='Pyr';
    end
    if all(arCh=='AUD')
        ChaStr='L5';
        ChaStr2='L4'; %if there is no channel 5 look for channel 4
    end
    if all(arCh=='Vis')
        ChaStr='L4';
        ChaStr2='L5'; %if there is no channel 5 look for channel 4
    end
    for g=1:size(fn,1)% each group   
        vfPeriodPzLfp=[];
        for k=1:length(group.(fn{g})) %each animal 
            animalrec=group.(fn{g}){k}(1:9);
            animal=group.(fn{g}){1,k}(1:6);
            if all(typeAUD(1:2)=='5K')
                nameprocesfile='_Process_PT.mat';% 
                typeDATAperiod=['DATAperiods5KHz'];
                typeAUDSS=typeDATAperiod(12:end);%'S1';;
                if all(animal=='SYN048')||all(animal=='SYN052')||all(animal=='SYN049')...
                        ||all(animal=='SYN057') ||all(animal=='SYN059') ||all(animal=='SYN058')|| all(animal=='SYN061') %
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
            
            rejnameVar=strcat('rejected_trials_',typeAUDSS);
%             if all(animalrec=='SYN052-06') || all(animalrec=='SYN052-05') ||  all(animalrec=='SYN048-07')
%                 trial2reject=[];
%             else
                trial2reject=Data.(rejnameVar);
%             end
            
            for h=1:50%length(DatArea{5,2}.(typeDATAperiod))
                  pera=[Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}'];                   
                if any(h==trial2reject)
                    continue
                end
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
            cfg.bpfreq         = [1 80];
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
            vfPeriodPzLfp=AverageTrials';%smooth(AverageTrials,SmoothWin1,'moving');   
            if all(arCh=='AUD')
                if  all(animal=='SYN051') || all(animal=='HIP013') || all(animal=='HIP017')...
                        || all(animal=='HIP007') || all(animal=='HIP011') || all(animal=='HIP014') || all(animal=='HIP004') 
                    vfPeriodPzLfp=-vfPeriodPzLfp;
                end
            end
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
            strTitle = [animalrec ' peaks' typeAUDSS];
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
            ioFileSave([env.outputDir, ID, '/',typeAUD,'/',gender,'/',fn{g},animalrec,Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, ID, '/',typeAUD,'/',gender,'/', fn{g},animalrec,Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, ID, '/',typeAUD,'/',gender,'/', fn{g},animalrec,Areas{a},'Ctx.eps'],'epsc')   
%                 pause % appuyer sur une touche pour continuer
            end
            if ~(bPlotRuns)
                %figure; plot per animal      
            subplot(1,length(typeDATAperiod),s)
            hp=plot(vtPeriodTimeline, vfPeriodPzLfp(:,1)); hold on       
            xlim(xlima) ; 
            title(strcat(animalrec, fn{g}, typeAUD ,'-S' ))
            xlabel('Time')
            ylabel('Amplitude (db)')
            end
            Alldates=vtTrough(vtTrough>0.005);
            AllProm=vfProminence(vtTrough>0.005);   
            FirstERPdate(k,:)=Alldates(1);
            FirstProm(k,:)=AllProm(1);
                
            close
            clear F freq dataFT TimeAll TrialAll trial2reject colCh1 colCh vfPeriodPzLfp AverageTrials AllProm Alldates vtTrough vfProminence     
        end
        FirstERPdateG{:,g}=FirstERPdate;
        FirstPromG{:,g}=FirstProm;
        VisALL{g,1}=ersp;
        MAA(:,g)=mean(ersp,2);
        stdg=std(ersp')/sqrt(size(ersp,2));
        SAA(:,g)=stdg;
        %figure; plot per animal  
        figPa=figure;
            for fo=1:size(ersp,2)         
                
                hp=plot(vtPeriodTimeline, ersp(:,fo)); hold on       
                xlim(xlima) ; 
                title(strcat('DG',typeAUD,'Hz-All subjects',fn{g}))
                xlabel('Time')
                ylabel('Power')        
            end
            legend(group.(fn{g}))
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/',gender,'/',fn{g},Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',gender,'/',fn{g},Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',gender,'/',fn{g},Areas{a},'Ctx.eps'],'epsc')
        clear ersp FirstERPdate FirstProm
    end  
%     C={'c',[1 0.35 0.4]};%,[0 0.550 0.700],[0 0.447 0.741],'b',,[1 0.5 0.7],[0.9 0.2 0.5],'m'
    C={'b','r','g',[0 0.447 0.741],'b',[1 0.35 0.4],[1 0.5 0.7],[0.9 0.2 0.5],'m'};%,[0 0.550 0.700]

    %% mean Aud-Aud Cortex
    fig2=figure;
    for ff=1:numel(fn)
        signalA=smooth(MAA(:,ff),SmoothWin2,'moving');  
        stSA=smooth(SAA(:,ff),SmoothWin2,'moving');  
        h1(2*ff-1)=plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
        plot(vtPeriodTimeline, signalA+stSA,':','color',C{ff}); hold on
        plot(vtPeriodTimeline, signalA-stSA,':','color',C{ff}); hold on
        xlim(xlima) ; 
%         ylim([-100 100]) ;
        title(strcat('Mean and std A1-AEP ',typeAUD,'-',Areas{a}))
        xlabel('Time')
        ylabel('Power')
    end
    
    groupe1=[VisALL{1,1}(:,:)'];%
    groupe2=[VisALL{2,1}(:,:)'];%%     
    groupe3=[VisALL{3,1}(:,:)'];%
    groupe4=[VisALL{4,1}(:,:)'];%

    [tscorep,~] = indepTtest(groupe3,groupe4,0,1);  %indepTtest pairedTtest
    dofp=size(groupe3,1) + size(groupe4,1);    
      tpvaluep=PlotTtestLine(tscorep,dofp,tpv);%plot and save figures
    IdxStp=find (tpvaluep);
    valsp = zeros(length(vtPeriodTimeline),1);
    valsp(IdxStp) =min(ylim);
    ha=bar(vtPeriodTimeline,valsp','FaceColor','b','EdgeAlpha',0);
    ha.FaceAlpha = 0.2;
    
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);   %indepTtest pairedTtest
    dof=size(groupe1,1) + size(groupe2,1)-1;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    IdxSt=find (tpvalue);
    vals = zeros(length(vtPeriodTimeline),1);
    vals(IdxSt) =min(ylim);
    
    h=bar(vtPeriodTimeline,vals','FaceColor','r','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;

% legend([h1(1),h1(3),h1(5),h1(7),h1(9),h1(11),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},fn{5},fn{6},'wt-het','het-hetK')%,h1(5),fn{3}
    legend([h1(1),h1(3),h1(5),h(1),ha(1)],fn{1},fn{2},fn{3},'Ctrl vs HypV','HypV-Hyp+LM')%,'het vs hetC','wt-het'
    ioFileSave([env.outputDir, ID, '/', typeAUD, '/',gender,'/','AEP',gender, Areas{a},'.png'],fig2);
    saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/',gender,'/','AEP',gender, Areas{a},'.pdf'],'pdf')
    clear h1
    

    %% Paired Plots
    figERP=figure;
    for ga=1:length(fn)      
        mean2r(ga)=mean(FirstPromG{1,ga});
        ste2r(ga)=std(FirstPromG{1,ga})/sqrt(size(FirstPromG{1,ga},1));
        AllVals{ga}=FirstPromG{1,ga};
        bar(ga,mean(FirstPromG{1,ga}),'FaceColor',C{ga});hold on   
    end
    errorbar([1:length(fn)],mean2r,ste2r,'.k');hold on 
    for ga=1:length(fn)  
        scatter(ga*ones(length(AllVals{ga}),1),AllVals{ga},40,'k','filled'); hold on
    end
    if pair==1 
        for ch=1:length(CGG)
            CHoseGRN=CGG{ch};
            IndexGr = find(contains(fn,CHoseGRN));
            for el=1:length(AllVals{1,IndexGr(1)})
                animal=group.(fn{IndexGr(1)}){el}(1:6);            
                for tg=IndexGr(1):IndexGr(end)
                    sss=find(contains(group.(fn{tg}),animal));
                    if ~isempty(sss)
                       EachS(:,tg)=AllVals{1,IndexGr(tg)}(sss,1);
                    else
                       continue 
                    end
                    SId{el,:}{tg}=sss;
                end
                EachS(EachS==0) = [];
                plot([IndexGr(1):((IndexGr(1)-1)+length(EachS))],EachS,'-ok'); hold on
                Aanimals{el,:}=EachS;
                clear EachS
            end
        end  
    end
    title('ERP amplitude')
    ax=gca;
    ax.YLabel.String = 'ERP amplitude';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=fn;
    namef1=[ 'Mean bars - Paired' typeAUD '-' Areas{a}];
    ioFileSave([env.outputDir,ID,'/',typeAUD,'/',gender, '/',namef1,'.png'],figERP);    
    saveas(figERP,[env.outputDir,ID,'/',typeAUD,'/',gender, '/',namef1,'.pdf'],'pdf')
    
    
    for mn=1:length(fn)
        [hfm,pfm(mn),ksstatfm,cvfm(mn)] = kstest(FirstPromG{1,mn});%normality test
    end  
    if length(fn)>2
        %create anovan
        Ya=[FirstPromG{1,1};FirstPromG{1,2};FirstPromG{1,3};FirstPromG{1,4}];
        g0=[ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);3*ones(length(group.(fn{3})),1);4*ones(length(group.(fn{4})),1)]; 
        g1 = [ones(length(group.(fn{1})),1);ones(length(group.(fn{2})),1);2*ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
        g2 = [ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
   
        %2 waysanovan        
     [pA,tblA,statsA] = anovan(Ya,{g2,g1},'model',2,'varnames',{'genotype','sex'});
     [comparison,means,hs,gnames] = multcompare(statsA,'Dimension',[1 2],'CType','lsd');   
         %1 way anovan        
     [pAa,tblAa,statsAa] = anovan(Ya,g0);
     [comparisona,meansa,ha,gnamesa] = multcompare(statsAa,'CType','lsd');   
    end
    [h,p] = ttest2(FirstPromG{1,1},FirstPromG{1,2});
    [ha,pa] = ttest2(FirstPromG{1,1},FirstPromG{1,3});
    [pMWm,hMWm,statsMWm] = ranksum(FirstPromG{1,1},FirstPromG{1,2},'method','approximate');%mann whitney /ranksum
    [pMWf,hMWf,statsMWf] = ranksum(FirstPromG{1,1},FirstPromG{1,3},'method','approximate');%mann whitney /ranksum

end
