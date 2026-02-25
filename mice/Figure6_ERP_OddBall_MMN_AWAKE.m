env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN*'); % ****  DATA DIRECTORY  ****
Areas={'AUD'};%,'Visual','PPC','AUD','HIP'
ID= 'SYN';
CGG=[{'het'}];%  {'wtvshet'}  {'wtFem'},{'hetFem'},{'wtMale'},{'hetMale'}
% % Oddball
group.wtFemES=[{'SYN052-03'},{'SYN059-02'},{'SYN069-03'},{'SYN058-06'},{'SYN047-02'},{'SYN050-05'}];%];%];%
group.wtMale=[{'SYN054-04'},{'SYN056-06'},{'SYN049-04'},{'SYN046-03'},{'SYN052-03'}];%,,{'SYN062-08'},{'SYN054-03'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}
group.hetFemES=[{'SYN051-01'},{'SYN065-06'},{'SYN066-05'},{'SYN067-10'},{'SYN068-03'},{'SYN070-03'}];%];%];%{'SYN051-04'}
group.hetMale=[{'SYN055-02'},{'SYN064-06'},{'SYN048-06'},{'SYN063-02'},{'SYN057-01'}];%,{'SYN055-07'},{'SYN057-03'} ,{'SYN048-03'}
% {'SYN064-01'},{'SYN048-06'}
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN052-03'},{'SYN058-09'},{'SYN047-02'},{'SYN050-05'}];%,{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}
% group.het=[{'SYN055-02'},{'SYN064-06'},{'SYN048-03'},{'SYN063-02'},{'SYN057-01'},{'SYN065-06'},{'SYN051-01'},{'SYN066-05'},{'SYN067-10'},{'SYN068-03'},{'SYN070-03'}];%,,{'SYN061-05'}{'SYN055-07'},{'SYN057-03'} ,{'SYN048-03'}
% 
% group.het=[{'SYN074-03'},{'SYN063-02'},{'SYN064-06'},{'SYN065-01'},{'SYN071-06'},{'SYN072-05'},{'SYN067-05'}];%,{'SYN055-07'},{'SYN057-03'} ,{'SYN048-03'}
% group.hetC=[{'SYN074-07'},{'SYN063-08'},{'SYN064-08'},{'SYN065-09'},{'SYN071-07'},{'SYN072-10'},{'SYN067-14'}];%];%,,,,SYN072-07 SYN064-09
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'}];%,,{'SYN050-05'}{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}

% group.hetV=[{'SYN071-10'},{'SYN072-05'},{'SYN074-10'}];%
% group.hetC=[{'SYN071-07'},{'SYN072-10'},{'SYN074-07'}];%
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'}];%,,{'SYN050-05'}{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}

% group.hetNKX=[{'NKX012-02'},{'NKX013-02'},{'NKX014-01'}];%

% group.HypV=[{'HIP001-02'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-01'}];%,,{'HIP002-02'}
% group.HypLM=[{'HIP003-01'},{'HIP005-01'},{'HIP006-01'}];%,,{'HIP004-01'},
% group.Ctrl=[{'HIP013-01'},{'HIP015-01'},{'HIP016-01'},{'HIP017-01'}];%-01'
% group.HypV=[{'HIP001-03'},{'HIP002-03'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-02'}];%,
% group.HypLM=[{'HIP012-01'},{'HIP003-01'},{'HIP004-01'},{'HIP005-01'},{'HIP006-01'},{'HIP011-01'},{'HIP014-01'}];%

pair=0;% 1 if paired samples, 0 if not

typeDG='OddBall1';% 'OddBall1';%_Veh_Cholinergic
typeDGL=1;
xlima=[-0.1 0.5];
ylima=[-100 50];
bl=-0.015;%-0.15;%-0.15;
tpv=1;
fn=fieldnames(group);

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
elseif length(fn)==1 && fn{1,1}(end)=='X'
   gender='male'; 
end
gender='test';
SmoothWin=2;%60
typeDATAperiod=[{'DATAperiodsS1'},{'DATAperiodsS2'}];%,{'DATAperiodsS3'},{'DATAperiodsS4'},{'DATAperiodsS5'},{'DATAperiodsSD'};%%,{'DATAperiodsS4'} CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz

fSamplingRate = 2000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks P1Peaksmeans
timeRefP1=[0, 0];%[0,0];%
% band filters
fTroughBand =  [0,35];%[0,10]; %strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,5]; % [0,3]very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.08; % nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,35]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,140]; % soft filter (Hz), for precise detection of peaks and troughs
fMinPeakDistance = ceil(50 * fSamplingRate / 1000);% millisec -> samples
fSampleWindowTrough = ceil(10 * fSamplingRate / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script)
fSampleWindowPeaks = ceil(10 * fSamplingRate / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script

for a=1:length(Areas)
        arCh=Areas{a}(1:3);
    if all(arCh=='HIP')
        ChaStr='Rad';
        ChaStr2='Pyr';
    end
    if all(arCh=='Vis') || all(arCh=='PPC')
        ChaStr='L4';
        ChaStr2='L5';
    end
    if all(arCh=='AUD')
        ChaStr='L5';
    end
    for g=1:size(fn,1)% each group
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k};
            if typeDGL==1
                nameprocesfile='_Process_OddBall.mat';% _ProcessWhisker
            end
            if typeDGL==2 
                if all(animal(1:6)=='SYN059') || all(animal(1:6)=='SYN058')
                    nameprocesfile='_Process_OddBall4.mat';% _ProcessWhisker                    
                else
                    nameprocesfile='_Process_OddBall2.mat';% _ProcessWhisker 
                end
            end
            if typeDGL==5
                nameprocesfile='_Process_OddBall5.mat';% _ProcessWhisker
            end
            if typeDGL==51
                nameprocesfile='_Process_OddBall51.mat';% _ProcessWhisker
            end
            matD = dir(strcat(matDi(1).folder,'/',ID,'/',group.(fn{g}){1,k},'/**/',group.(fn{g}){1,k}(1:end-3),'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));            
            %organize data for fieldtriptoolbox
            St=5;
            permAr=[];                    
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
            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            for s= 1:length(typeDATAperiod)
                typeAUDSS=typeDATAperiod{1,s}(end-1:end);
                alltypeAUD{1,s}=typeAUDSS;
                rejnameVar=strcat('rejected_trials_',typeAUDSS);
                trial2reject=Data.(rejnameVar);
                peraL=[];
                timeL=[];
                for h=1:length(DatArea{St,colCh}.(typeDATAperiod{1,s}))          
                    if any(h==trial2reject)
                        continue
                    end
                    pera=Data.(Areas{a}){St,colCh}.(typeDATAperiod{1,s}){1,h}';     
                    peraL=[peraL;pera];
                    timeL=[timeL;Data.timeline/1000];  
                end
                numtrial2keep=ones(size(peraL,1),1);
                peraLc=mat2cell(peraL,numtrial2keep);
                timeLc=mat2cell(timeL,numtrial2keep);
                dataFT.trial=peraLc';
                dataFT.time=timeLc';  
                dataFT.label=chInfo;
                dataFT.fsample=fSamplingRate;
                
                cfg                = [];
                cfg.bpfilter       = 'yes';
                cfg.bpfreq         = [1 70];
                cfg.detrend        = 'yes';     % removing linear trends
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
                vfPeriodPzLfp=smooth(AverageTrials,SmoothWin,'lowess');
                if all(arCh=='AUD')
                    if  all(animal(1:6)=='SYN049')  || all(animal(1:6)=='HIP002') ...
                           || all(animal(1:6)=='HIP007')|| all(animal(1:6)=='HIP003')|| all(animal(1:6)=='HIP006')...
                           ||all(animal(1:6)=='HIP015') || all(animal(1:6)=='SYN065')|| all(animal(1:6)=='SYN067')%
                        vfPeriodPzLfp=-vfPeriodPzLfp;
                    end
                end

                idx0=find(vtPeriodTimeline==0);
                fStd  = std(vfPeriodPzLfp(1:idx0));
                ersp{s,:}(:,k)=vfPeriodPzLfp; %#ok<SAGROW>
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
                ioFileSave([env.outputDir, ID,'/', typeDG,'/',gender, '/',fn{g},animal,typeDG,typeAUDSS,Areas{a},'Ctx.png'],figPa);
                saveas(figPa,[env.outputDir, ID,'/', typeDG,'/',gender, '/', fn{g},animal,typeDG,typeAUDSS,Areas{a},'Ctx.pdf'],'pdf')
%                 pause % appuyer sur une touche pour continuer
                end
                if ~(bPlotRuns)
                    %figure; plot per animal      
                subplot(1,length(typeDATAperiod),s)
                hp=plot(timeline, vfPeriodPzLfp(:,1)); hold on       
                xlim(xlima) ; 
                title(strcat(animal, fn{g}, typeDG ,'-S' ,typeAUDSS))
                xlabel('Time')
                ylabel('Amplitude (mV)')
                end
                if  all(animal(1:6)=='SYN061') && s==1
                    Alldates=vtTrough(vtTrough>0.33);
                    AllProm=vfProminence(vtTrough>0.33);  
                else
                   Alldates=vtTrough(vtTrough>0.01);
                   AllProm=vfProminence(vtTrough>0.01);  
                end
                FirstERPdate(k,s)=Alldates(1);
                FirstProm(k,s)=abs(AllProm(1));
                
                clear vfPeriodPzLfp AllProm Alldates vtTrough vfProminence     
                close 
            end
        end
        MMN{g,:}=ersp{2,1}-ersp{1,1};
        FirstERPdateG{:,g}=FirstERPdate;
        FirstPromG{:,g}=-FirstProm;   
        figmean=figure;
        C={'b','r','g','c',[0.12 0.46 1],'b',[0.98 0.41 0.98],[1 0.12 0.6],[1 0.12 0.35],'m'};%  ,[0 0.550 0.700]
         ps=0;
         evtsofInt=[1,2];%[1,2,3,4,5];%************************************
        for sg=evtsofInt%1:length(ersp) 
            ps=1+ps;
            rmean=mean(ersp{sg,1},2);
            rstd=std(ersp{sg,1}')/sqrt(size(ersp{sg,1},2));
            subplot(1,length(evtsofInt),ps)
            h1(2*sg-1)=plot(vtPeriodTimeline, rmean,'color',C{sg},'LineWidth',1.5); hold on
            plot(vtPeriodTimeline, rmean+rstd',':','color',C{sg}); hold on
            plot(vtPeriodTimeline, rmean-rstd',':','color',C{sg}); hold on
            set(gca,'XDir','normal','YDIR','normal');
            xlim(xlima)
            ylim([ylima])
            ylabel('Amplitude (mV)');
            xlabel('Temps (s)');
            ids=alltypeAUD{1,sg};          
            title([fn{g} 'S' ids]);
            hold on;
            line([0;0],[min(ylim);100],'linestyle','--','color','r');
            namef1=[fn{g} 'mean Traces' typeDG Areas{a} 'Ctx'];
        end

        ioFileSave([env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.fig'],figmean);    
        saveas(figmean,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.png'],'png')
        saveas(figmean,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.eps'],'epsc')
        clear ersp FirstProm
    end

    for gg=1:length(fn)    
        maxpro(gg)=max(FirstPromG{1,gg}(:));
    end
    maxForAx=max(maxpro)+max(maxpro)/10;
    M1=[];
    for gg=1:length(fn)     
        [pap(gg),hap(gg),statp(gg)] = signrank(FirstPromG{1,gg}(:,1),FirstPromG{1,gg}(:,2));    
        figMfWTH=figure;
        mean2=mean(FirstPromG{1,gg}(:,evtsofInt));
        M1=[M1,FirstPromG{1,gg}(:,evtsofInt)'];
        ste2=std(FirstPromG{1,gg}(:,evtsofInt))/sqrt(size(FirstPromG{1,gg}(:,evtsofInt),1));
        bar([1:length(evtsofInt)],mean2,'FaceColor',C{gg});hold on    
        errorbar([1:length(evtsofInt)],mean2,ste2,'.k');hold on 
        for el=1:size(FirstPromG{1,gg}(:,evtsofInt),1)
            animalLab{el}=group.(fn{gg}){el};            
            EachS=FirstPromG{1,gg}(el,evtsofInt);        
            h(el)=plot(1:length(evtsofInt),EachS,'-ok','MarkerSize', 6); hold on
            clear EachS
        end
%         legend(h,animalLab,'Location','northwest');
        title(strcat(fn(gg), 'mean ERP amplitude')) 
%         ylim([0 maxForAx])
        ylim([-250 0])
        ax=gca;
        ax.YLabel.String = 'mean amplitude';
        ax.XTick=[1:length(FirstPromG{1,gg})];
        ax.XTickLabel=alltypeAUD(evtsofInt);
        namef1=[fn{gg} 'ERPmeanBars' typeDG Areas{a} 'Ctx'];
        ioFileSave([env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.fig'],figMfWTH);    
        saveas(figMfWTH,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.png'],'png')
        saveas(figMfWTH,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.pdf'],'pdf')
    end 

    for m=1:length(fn)      
        [hf1,pf1(m),ksstatf1,cvf1(m)] = kstest(FirstPromG{1,m}(:,1));%normality test
        [hf2,pf2(m),ksstatf2,cvf2(m)] = kstest(FirstPromG{1,m}(:,2));%normality test
        [p21(m),h21,stat21{m}]=signrank(FirstPromG{1,m}(:,1),FirstPromG{1,m}(:,2),'method','approximate');%
        [htt21(m),ptt21(m),stattt21{m}]=ttest(FirstPromG{1,m}(:,1),FirstPromG{1,m}(:,2));%
    end 
    if length(fn)==4
        Yap=[M1(1,:),M1(1,:)];
        g1pa = [ones(length(FirstPromG{1,1}),1);2*ones(length(FirstPromG{1,2}),1);3*ones(length(FirstPromG{1,3}),1);4*ones(length(FirstPromG{1,4}),1)]; 
        g1pa = [g1pa;g1pa];
%         g1p = [repmat(fn{1}(1:2),length(FirstPromG{1,1}),1);repmat(fn{2}(1:2),length(FirstPromG{1,2}),1);repmat(fn{3}(1:2),length(FirstPromG{1,3}),1);repmat(fn{4}(1:2),length(FirstPromG{1,4}),1)]; 
%         g1p = [g1p;g1p];
        g2p = [repmat(fn{1}(3:4),length(FirstPromG{1,1}),1);repmat(fn{2}(3:4),length(FirstPromG{1,2}),1);repmat(fn{3}(4:5),length(FirstPromG{1,3}),1);repmat(fn{4}(4:5),length(FirstPromG{1,4}),1)]; 
        g2p = [g2p;g2p];
        g3p = [repmat('S1',length(M1),1);repmat('S2',length(M1),1)];
        [pAp,tblAp,statsAp] = anovan(Yap,g1pa);
        [comparisonp,meansp,hp,gnamesp] = multcompare(statsAp);
    end

%% figure ratio
    figRatio=figure;
    for ga=1:length(fn)      
        ratio=abs(FirstPromG{1,ga}(:,2))./abs(FirstPromG{1,ga}(:,1));
        mean2r(ga)=mean(10*log10(ratio));
        ste2r(ga)=std(10*log10(ratio))/sqrt(size(ratio,1));
        ratioA{ga}=10*log10(ratio);%
        bar(ga,mean(10*log10(ratio)),'FaceColor',C{ga});hold on   
    end
    errorbar([1:length(fn)],mean2r,ste2r,'.k');hold on 
    for ga=1:length(fn)  
        scatter(ga*ones(length(ratioA{ga}),1),ratioA{ga},40,'k','filled'); hold on
    end
    if pair==1 
        for ch=1:length(CGG)
            CHoseGRN=CGG{ch};
            IndexGr = find(contains(fn,CHoseGRN));
            for el=1:length(ratioA{1,IndexGr(1)})
                animal=group.(fn{IndexGr(1)}){el}(1:6);            
                for tg=IndexGr(1):IndexGr(end)
                    sss=find(contains(group.(fn{tg}),animal));
                    if ~isempty(sss)
                       EachS(:,tg)=ratioA{1,IndexGr(tg)}(sss,1);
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
    title(strcat(fn(gg), 'mean ratio 2/1st'))
    ax=gca;
    ax.YLabel.String = 'mean ratio 2/1st';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=fn;
    namef1=[fn{gg} 'ERPmeanRatioBars' typeDG Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.fig'],figRatio);    
    saveas(figRatio,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.png'],'png')
    saveas(figRatio,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.pdf'],'pdf')
    
    
    %test normality
    for m=1:length(fn)
        logedRatio=ratioA{1,m};
        [hf,pf(m),ksstatf,cvf(m)] = kstest(logedRatio);%normality test
    end 
    if length(fn)>2
        %create anovan
        Yapr=[ratioA{1,1};ratioA{1,2};ratioA{1,3};ratioA{1,4}];
        g1p = [ones(length(ratioA{1,1}),1);2*ones(length(ratioA{1,2}),1);3*ones(length(ratioA{1,3}),1);4*ones(length(ratioA{1,4}),1)]; 
        %         g2p = [ones(length(FirstPromMMNG{1,1}),1);2*ones(length(FirstPromMMNG{1,2}),1);ones(length(FirstPromMMNG{1,3}),1);2*ones(length(FirstPromMMNG{1,4}),1)]; 
        g1pr = [repmat(fn{1}(1:2),length(ratioA{1,1}),1);repmat(fn{2}(1:2),length(ratioA{1,2}),1);repmat(fn{3}(1:2),length(ratioA{1,3}),1);repmat(fn{4}(1:2),length(ratioA{1,4}),1)]; 
        g2pr = [repmat(fn{1}(3:4),length(ratioA{1,1}),1);repmat(fn{2}(3:4),length(ratioA{1,2}),1);repmat(fn{3}(4:5),length(ratioA{1,3}),1);repmat(fn{4}(4:5),length(ratioA{1,4}),1)]; 
        %anovan/KriuskalWallis        
        [pAp,tblAp,statsAp] = anovan(Yapr,{g1pr,g2pr},'model',2,'varnames',{'genotype','sex'});%g1p);%
        [comparisonp,meansp,hp,gnamesp] = multcompare(statsAp,'Dimension',[1 2],'CType','lsd');
    end

    [Hr1,Pr1,CIr1,STATSr1] = ttest2(ratioA{1,1},ratioA{1,3});%
    [Hr2,Pr2,CIr2,STATSr2] = ttest2(ratioA{1,2},ratioA{1,3});%
    [Hr,Pr,CIr,STATSr] = ttest2(ratioA{1,1},ratioA{1,2});%
    [pMW,hMW,statsMW] = ranksum(ratioA{1,1},ratioA{1,2},'method','approximate');%
    
    fig2=figure;
    for ff=1:numel(fn)
        signalA=mean(MMN{ff,:},2);  
        stSA=std(MMN{ff,:}')/sqrt(size(MMN{ff,:},2));  
        h1(2*ff-1)=plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
        plot(vtPeriodTimeline, signalA+stSA',':','color',C{ff}); hold on
        plot(vtPeriodTimeline, signalA-stSA',':','color',C{ff}); hold on
        xlim([-0.1 0.5]) ; 
        line([0;0],[min(ylim);max(ylim)],[0,0],'linestyle','--','color','r', 'linewidth',2);
%         ylim([-100 100]) ;
        title(strcat('Mean and std','-',Areas{a}))
        xlabel('Time')
        ylabel('Power');
    end
    
    groupe1=[MMN{1,1}(:,:)'];%
    groupe2=[MMN{2,1}(:,:)'];%
%     groupe2a=[MMN{3,1}(:,:)'];%
%     groupe3=[MMN{4,1}(:,:)'];%
%     [tscorep,~] = indepTtest(groupe2a,groupe3,0,1);  
%     dofp=size(groupe2a,1) + size(groupe3,1)-1;    
%     tpvaluep=PlotTtestLine(tscorep,dofp,tpv);%plot and save figures
%     IdxStp=find (tpvaluep);
%     valsp = zeros(length(vtPeriodTimeline),1);
%     valsp(IdxStp) =min(ylim);
%     ha=bar(vtPeriodTimeline,valsp','FaceColor','b','EdgeAlpha',0);
%     ha.FaceAlpha = 0.2;
    
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);   
    dof=size(groupe1,1) + size(groupe2,1)-1;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    IdxSt=find (tpvalue);
    vals = zeros(length(vtPeriodTimeline),1);
    vals(IdxSt) =min(ylim);
    
    h=bar(vtPeriodTimeline,vals','FaceColor','r','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;

% legend([h1(1),h1(3),h1(5),h1(7),h1(9),h1(11),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},fn{5},fn{6},'wt-het','het-hetK')%,h1(5),fn{3}
    legend([h1(1),h1(3),h(1)],fn{1},fn{2}, gender)%,h1(5),h1(7),fn{3},fn{4}
    ioFileSave([env.outputDir, ID,'/', typeDG, '/',gender, '/','MMN',gender,Areas{a},'.fig'],fig2);
    saveas(fig2,[env.outputDir,ID,'/', typeDG, '/',gender, '/','MMN',gender,Areas{a},'.png'],'png')
    saveas(fig2,[env.outputDir,ID,'/', typeDG, '/',gender, '/','MMN',gender,Areas{a},'.pdf'],'pdf')
    
%% %MissMatch Negativity RUN FOR MANUAL DETECTION
%     for ff=1:numel(fn)
%         for s=1:size(MMN{ff,:},2)
%             figure
%             signalA=MMN{ff,:}(:,s);  
%             line([0;0],[min(ylim);max(ylim)],[0,0],'linestyle','--','color','r', 'linewidth',2);
%             plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
%             xlim([-0.1 0.5]) ; 
%             pause
%             close
%         end
%         
%         title(strcat('Mean and std','-',Areas{a}))
%         xlabel('Time')
%         ylabel('Power');
%     end
%% CUANTIFY
    MMNdetection=xlsread('D:\GDC\ANALYSIS\ball_tasks\input\MMN_manualDetection_First\MMN_manualDetection.xlsx');            
    fga=figure; 
    group1Amp= MMNdetection(1:length(group.(fn{1}))); 
    group2Amp=MMNdetection(length(group.(fn{1}))+1:length(group.(fn{1}))+length(group.(fn{2}))); 
    if length(fn)>2
        group3Amp=MMNdetection(length(group.(fn{1}))+ length(group.(fn{2}))+1:length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3}))); 
        group4Amp=MMNdetection(length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3}))+1:length(ManualDetection)); 
        all={group1Amp',group2Amp',group3Amp',group4Amp'};
    elseif length(fn)==2
        all={group1Amp',group2Amp'};
    end
    
    for m=1:length(fn)       
        meana(m)=mean(all{1,m});
        ste(m)=std(all{1,m})/sqrt(length(all{1,m}));           
    end
    bar(1:length(fn),meana);hold on    
    errorbar(1:length(fn), meana,ste,'ok');hold on      
    g2=[];
    for l=1:length(fn)
        plot(l*ones(size(all{1,l},2),1),all{1,l},'.','MarkerSize', 15,'Color','k');hold on  
        %exctract the gender Id of eah group
%         G    = cell(1, length(group.(fn{l})));
%         G(:) = {fn{l}(3:4)};
%         g2 = [g2,G];
    end
    set(gca,'XDir','normal','YDIR','normal');
    ylabel('Amplitude (db)');
    title([Areas{a} 'mean ERP delay']);    hold on;
    ax=gca;
    ax.YLabel.String = 'time(s)';
    ax.XTick=[1: length(FirstERPdateG)];
    ax.XTickLabel=fn;

    namef1=[ 'MMN Amplitude mean bars' Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID,filesep,typeDG,filesep,gender,filesep,namef1,'.fig'],fga);    
    saveas(fga,[env.outputDir,ID,filesep,typeDG,filesep,gender,filesep,namef1,'.png'],'png')
    saveas(fga,[env.outputDir,ID,filesep,typeDG,filesep,gender,filesep,namef1,'.pdf'],'pdf')   

    if length(fn)>2
        %create anovan
        Ya=[group1Amp,group2Amp,group3Amp,group4Amp]';
        g1 = [ones(length(group.(fn{1})),1);ones(length(group.(fn{2})),1);2*ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
    %anovan        
     [pAm,tblAm,statsAm] = anovan(Ya,{g1,g2});
    end
        
    [hkm,pkm(a),ksstatkm,cvkm(a)] = kstest(group1Amp);%normality test
    [h2km,p2km(a),ksstat2km,cv2km(a)] = kstest(group2Amp);%normality test
    [hm,pm(a),cim,statsm(a)] = ttest2(group1Amp,group2Amp);%t student
    [pMWm,hMWm,statsMWm] = ranksum(group1Amp,group2Amp);%mann whitney /ranksum
    


end
