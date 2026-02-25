env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN*'); % ****  DATA DIRECTORY  ****
Areas={'AUD'};%,'Visual','PPC','AUD','HIP'
ID= 'SYN';
CGG=[{'wtvshet'}];%{'wtFem'},{'hetFem'},{'wtMale'},{'hetMale'} 'wtvshet'   
% % Oddball
group.wtMale=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'}];%,
group.wtFemES=[{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'},{'SYN050-05'}];%

group.hetMale=[{'SYN055-02'},{'SYN064-06'},{'SYN048-03'},{'SYN063-02'},{'SYN057-01'}];%,
group.hetFemES=[{'SYN065-06'},{'SYN051-06'},{'SYN066-05'},{'SYN067-10'},{'SYN068-03'},{'SYN070-03'}];%
 
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'},{'SYN050-05'}];%,{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}
% group.het=[{'SYN055-02'},{'SYN064-06'},{'SYN048-03'},{'SYN063-02'},{'SYN057-01'},{'SYN065-06'},{'SYN051-01'},{'SYN066-05'},{'SYN067-10'},{'SYN068-03'},{'SYN070-03'}];%,,{'SYN061-05'}{'SYN055-07'},{'SYN057-03'} ,{'SYN048-03'}

% group.het=[{'SYN074-03'},{'SYN063-02'},{'SYN064-06'},{'SYN065-01'},{'SYN071-06'},{'SYN072-05'},{'SYN067-05'}];%,{'SYN055-07'},{'SYN057-03'} ,{'SYN048-03'}
% group.hetC=[{'SYN074-07'},{'SYN063-08'},{'SYN064-08'},{'SYN065-09'},{'SYN071-07'},{'SYN072-10'},{'SYN067-14'}];%];%,,,,SYN072-07 SYN064-09
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'}];%,,{'SYN050-05'}{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}

% group.hetV=[{'SYN071-10'},{'SYN072-10'},{'SYN074-10'}];%
% group.hetC=[{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%
% group.wt=[{'SYN054-04'},{'SYN056-06'},{'SYN052-03'},{'SYN049-04'},{'SYN046-03'},{'SYN059-02'},{'SYN069-03'},{'SYN062-08'},{'SYN058-09'},{'SYN047-02'}];%,,{'SYN050-05'}{'SYN054-02'},{'SYN056-01'},{'SYN049-04'},{'SYN046-03', o 9}

% group.hetNKX=[{'NKX012-02'},{'NKX013-02'},{'NKX014-01'}];%

% group.Ctrl=[{'HIP013-01'},{'HIP015-01'},{'HIP016-01'},{'HIP017-01'}];%-01'
% group.HypV=[{'HIP001-03'},{'HIP002-03'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-02'}];%,
% group.HypLM=[{'HIP012-01'},{'HIP003-01'},{'HIP004-01'},{'HIP005-01'},{'HIP006-01'},{'HIP011-01'},{'HIP014-01'}];%

fn=fieldnames(group);
% gender='HET';
typeDG='OddBall1';%'OddBall1_Cholinergic';%
typeDGL=1;%str2double(typeDG(8:end));
if length(fn)==2 && fn{1,1}(end)=='t'
   gender='all'; 
elseif length(fn)==2 && fn{1,1}(end)=='S'
   gender='female'; 
elseif length(fn)==2 && fn{1,1}(end)=='e'
   gender='male';    
elseif length(fn)==4 && fn{1,1}(end)=='e'
   gender='FemaleMale'; 
elseif length(fn)==3 && fn{2,1}(end)=='C'
   gender='allCholi'; 
elseif length(fn)==1 && fn{1,1}(end)=='X'
   gender='male'; 
end
gender='all';
xlima=[-0.1 0.5];
ylima=[-400 100];
bl=-0.015;
tpv=1;
SmoothWin=10;%60
typeDATAperiod=[{'DATAperiodsS1'},{'DATAperiodsS2'},{'DATAperiodsS3'},{'DATAperiodsS4'},{'DATAperiodsS5'},{'DATAperiodsSD'}];%;%% CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
comp=[{'standard'},{'deviant'}];
fSamplingRate = 2000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks
timeRefP1=[0,0];%[-0.2, 0];
% band filters
fTroughBand = [0,15]; % [0,35]strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,4]; % [0,3]very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.15; % nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,15]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,60]; % soft filter (Hz), for precise detection of peaks and troughs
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
            for c=1:length(comp)
                if c==1
                    peraLS=[];
                    timeLS=[];
                    for s= 1:4%length(typeDATAperiod)
                        typeAUDSS=typeDATAperiod{1,s}(end-1:end);
                        alltypeAUD{1,s}=typeAUDSS;
                        rejnameVar=strcat('rejected_trials_',typeAUDSS);
                        trial2reject=Data.(rejnameVar);
                        peraL=[];
                        timeL=[];
                        for h=1:50%length(DatArea{St,colCh}.(typeDATAperiod{1,s}))          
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
                        peraLS=[peraLS;peraLc];
                        timeLS=[timeLS;timeLc];
                    end
                    dataFT.trial=peraLS';
                    dataFT.time=timeLS';  
                    dataFT.label=chInfo;
                    dataFT.fsample=fSamplingRate;
                elseif c==2
                    typeAUDSS=typeDATAperiod{1,6}(end-1:end);
                    alltypeAUD{1,6}=typeAUDSS;
                    rejnameVar=strcat('rejected_trials_',typeAUDSS);
                    trial2reject=Data.(rejnameVar);
                    peraL=[];
                    timeL=[];
                    for h=1:length(DatArea{St,colCh}.(typeDATAperiod{1,s}))          
                        if any(h==trial2reject)
                            continue
                        end
                        pera=Data.(Areas{a}){St,colCh}.(typeDATAperiod{1,6}){1,h}';     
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
                end

                cfg                = [];
                cfg.bpfilter       = 'yes';
                cfg.bpfreq         = [1 80];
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
                    if  all(animal(1:6)=='SYN049') || all(animal(1:6)=='SYN066') || all(animal(1:6)=='SYN067')|| all(animal(1:6)=='HIP002')...
                           || all(animal(1:6)=='HIP007')|| all(animal(1:6)=='HIP003')|| all(animal(1:6)=='HIP006')
                        vfPeriodPzLfp=-vfPeriodPzLfp;
                    end
                end
                idx0=find(vtPeriodTimeline==0);
                fStd  = std(vfPeriodPzLfp(1:idx0));
                ersp1{c,:}=vfPeriodPzLfp; 
                clear vfPeriodPzLfp AllProm Alldates vtTrough vfProminence     
            end
            ersp=ersp1{2,1}-ersp1{1,1}; %%#ok<SAGROW>
            [vfProminenceMMN,vtLeftPeaks,vtRightPeaks,vfLeftPeaks,vfRightPeaks,...
            vfTroughFiltered,vfFineFiltered,vfPeakFiltered,vfRunMean,vfMinThr,...
            vfTrough,vtTroughMMN]=peakdetectERP(ersp,vtPeriodTimeline,...
            fSamplingRate,fLocalExtremaBand,bAmplitudeMethod,fTroughBand,...
            fMinPeakDistance,fSampleWindowTrough,fTroughThrBand,fThrStdMult,...
            fStd,fPeaksBand,fSampleWindowPeaks,fThrAmpFactor,timeRefP1);
            vfProminenceMMN=-vfProminenceMMN;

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
            [~,plotParams] = diPlot({vtPeriodTimeline},{ersp}, plotParams); % original signal
            plotParams.colorStartIndex = 0;
            [~,plotParams] = diPlot({vtPeriodTimeline},{vfFineFiltered}, plotParams); % less filtered for fine tuned extremas
            plotParams.colorStartIndex = 2;
            [~,plotParams] = diScatter({vtTroughMMN}, {vfTrough}, plotParams); % troughs
            [~,plotParams] = diScatter({vtLeftPeaks,vtRightPeaks}, {vfLeftPeaks,vfRightPeaks}, plotParams); % peaks
            plotParams.colorStartIndex = 3;
            vfYProm = horzcat(vfTrough,vfTrough+vfProminenceMMN);
            figPa = diPlotVertBar(vtTroughMMN, vfYProm, plotParams);
            
%                 pause % appuyer sur une touche pour continuer
                
            %save data
            AlldatesMMN=vtTroughMMN(vtTroughMMN>0.01 & vtTroughMMN<0.1);
            AllPromMMN=vfProminenceMMN(vtTroughMMN>0.01 & vtTroughMMN<0.1);  
            if isempty(AlldatesMMN)
               AlldatesMMN=0; 
               AllPromMMN=0; 
            end
            FirstERPMMN(k,:)=AlldatesMMN(1);
            FirstPromMMN(k,:)=AllPromMMN(1);
            MMN{g,:}(:,k)=ersp;
            STDDeV{g,:}(:,k)=ersp1;
            close
            clear ersp ersp AllPromMMN AlldatesMMN
        end
        FirstdateMMNG{:,g}=FirstERPMMN;
        FirstPromMMNG{:,g}=FirstPromMMN;
        clear ersp FirstProm FirstERPMMN FirstPromMMN FirstERPdate FirstProm 

    end       
    C={'b','r','g',[0.12 0.46 1],[0.98 0.41 0.98],[1 0.12 0.6],[1 0.12 0.35],'m'};%  ,[0 0.550 0.700]
    evtsofInt=[1,2];%[1,2,3];%
    for g=1:length(fn)
        figmean=figure;        
        ps=0;
        for sg=evtsofInt%1:length(ersp) 
            ps=1+ps;
            allErp=cell2mat(STDDeV{g,1}(sg,:));
            rmean=mean(allErp,2);
            rstd=std(allErp')/sqrt(size(allErp,2));
            subplot(1,length(evtsofInt),ps)
            h1(2*g-1)=plot(vtPeriodTimeline, rmean,'color',C{g},'LineWidth',1.5); hold on
            plot(vtPeriodTimeline, rmean+rstd',':','color',C{g}); hold on
            plot(vtPeriodTimeline, rmean-rstd',':','color',C{g}); hold on
            set(gca,'XDir','normal','YDIR','normal');
            xlim(xlima)
            ylim(ylima)
            ylabel('Amplitude (mV)');
            xlabel('Temps (s)');
            ids=alltypeAUD{1,g};          
            title([fn{g} 'S' ids]);
            hold on;
            line([0;0],[min(ylim);100],'linestyle','--','color','r');
            namef1=[fn{g} 'mean Traces std dev' typeDG Areas{a} 'Ctx'];
        end
    ioFileSave([env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.fig'],figmean);    
    saveas(figmean,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.png'],'png')
    saveas(figmean,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.pdf'],'pdf')
    end

    %% First peak of MMN
    figMMN=figure;
    for gg=1:length(fn)              
        mean2=mean(FirstPromMMNG{1,gg});
        mS(gg)=mean2;
        ste2=std(FirstPromMMNG{1,gg})/sqrt(size(FirstPromMMNG{1,gg},1));
        sS(gg)=ste2;
        bar(gg,mean2,'FaceColor',C{gg});hold on    
        errorbar(gg,mean2,ste2,'ok');hold on 
        scatter(gg*ones(length(FirstPromMMNG{1,gg}),1),FirstPromMMNG{1,gg},[],'k','filled'); hold on
        title(strcat( 'mean MMN FirstPeak amplitude'))
        ylim([-600 0])
        ax=gca;
        ax.YLabel.String = 'mean amplitude';
        ax.XTick=[1:length(fn)];
        ax.XTickLabel=fn;
    end
    namef1=[fn{gg} 'MMNmeanFirstNegativePeakBars' typeDG Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.png'],figMMN);    
    saveas(figMMN,[env.outputDir,ID,'/',typeDG,'/',gender, '/',namef1,'.pdf'],'pdf');           
    %test normality
    for m=1:length(fn)
        [hf,pf(m),ksstatf,cvf(m)] = kstest(FirstPromMMNG{1,m});%normality test
    end 
%     [h,p(a),ci,stats(a)] = ttest2(FirstPromMMNG{1,1},FirstPromMMNG{1,2});%t student
%     [pMf,hMf,statsMf] = ranksum(FirstPromMMNG{1,1},FirstPromMMNG{1,3},'method','approximate');%mann whitney /ranksum
%     [pMm,hMm,statsMm] = ranksum(FirstPromMMNG{1,2},FirstPromMMNG{1,4},'method','approximate');%mann whitney /ranksum
    if length(fn)>3
        %create anovan
        Yap=[FirstPromMMNG{1,1};FirstPromMMNG{1,2};FirstPromMMNG{1,3};FirstPromMMNG{1,4}];
        %         g1p = [ones(length(FirstPromMMNG{1,1}),1);ones(length(FirstPromMMNG{1,2}),1);2*ones(length(FirstPromMMNG{1,3}),1);2*ones(length(FirstPromMMNG{1,4}),1)]; 
        %         g2p = [ones(length(FirstPromMMNG{1,1}),1);2*ones(length(FirstPromMMNG{1,2}),1);ones(length(FirstPromMMNG{1,3}),1);2*ones(length(FirstPromMMNG{1,4}),1)]; 
        g1p = [repmat(fn{1}(1:2),length(FirstPromMMNG{1,1}),1);repmat(fn{2}(1:2),length(FirstPromMMNG{1,2}),1);repmat(fn{3}(1:2),length(FirstPromMMNG{1,3}),1);repmat(fn{4}(1:2),length(FirstPromMMNG{1,4}),1)]; 
        g2p = [repmat(fn{1}(3:4),length(FirstPromMMNG{1,1}),1);repmat(fn{2}(3:4),length(FirstPromMMNG{1,2}),1);repmat(fn{3}(4:5),length(FirstPromMMNG{1,3}),1);repmat(fn{4}(4:5),length(FirstPromMMNG{1,4}),1)]; 
        %anovan/KriuskalWallis        
        [pAp,tblAp,statsAp] = anovan(Yap,{g1p,g2p},'model',2,'varnames',{'genotype','sex'});
        [comparisonp,meansp,hp,gnamesp] = multcompare(statsAp,'Dimension',[1 2]);
    end
    %MissMatch Negativity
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
    
%     groupe1=[MMN{1,1}(:,:)'];%
%     groupe2=[MMN{2,1}(:,:)'];%   
%     [tscore,~] = indepTtest(groupe1,groupe2,0,1);   %indepTtest
%     dof=size(groupe1,1) + size(groupe2,1)-1;
%     tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
%     IdxSt=find (tpvalue);
%     vals = zeros(length(vtPeriodTimeline),1);
%     vals(IdxSt) =min(ylim);
    
%     h=bar(vtPeriodTimeline,vals','FaceColor','r','EdgeAlpha',0);hold on
%     h.FaceAlpha = 0.2;
% legend([h1(1),h1(3),h1(5),h1(7),h1(9),h1(11),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},fn{5},fn{6},'wt-het','het-hetK')%,h1(5),fn{3}
%     legend([h1(1),h1(3),h(1)],fn{1},fn{2},'p<0.05' )%gender,h1(5),h1(7),fn{3},fn{4},h1(5),fn{3}
    legend([h1(1),h1(3),h1(5)],fn{1},fn{2},fn{3}  )%    
    ioFileSave([env.outputDir, ID,'/',typeDG, '/',gender, '/','MMN',gender,Areas{a},'.png'],fig2);
    saveas(fig2,[env.outputDir,ID,'/',typeDG, '/',gender, '/','MMN',gender,Areas{a},'.pdf'],'pdf')

    %MissMatch Negativity RUN FOR MANUAL DETECTION
    for ff=1:numel(fn)
        for s=1:size(MMN{ff,:},2)
            figure
            signalA=MMN{ff,:}(:,s);  
            line([0;0],[min(ylim);max(ylim)],[0,0],'linestyle','--','color','r', 'linewidth',2);
            plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
            xlim([-0.1 0.5]) ; 
            pause
            close
        end       
    end
    % %MissMatch Negativity AUTOMATIC DETECTION (mean (70-120 ms)
%     MMNdetection=[]
%     for ff=1:numel(fn)
%         for s=1:size(MMN{ff,:},2)
%             figure
%             signalA=MMN{ff,:}(:,s);  
%             [Mf2,idx70]=min(abs(vtPeriodTimeline - (0.07)));
%             [Mf2,idx120]=min(abs(vtPeriodTimeline - (0.12)));
%             fmean(s)  = max(signalA(idx70:idx120));
%             close
%         end 
%         MMNdetection=[MMNdetection;fmean'];
%         clear fmean
%     end

% %% CUANTIFY MANUAL/AUTOMATIC DETECTION
    if all(ID=='SYN')
        namefile='\MMN_manualDetection_Std\MMN_manualDetection211020.xlsx';   
    elseif all(ID=='NKX')
        namefile='\MMN_manualDetection_Std\MMN_manualDetectionNKX.xlsx';   
    end
    MMNdetection=xlsread([env.inputDir,namefile]);            
    fga=figure; 
    group1Amp= MMNdetection(1:length(group.(fn{1})),1); 
    group2Amp=MMNdetection(length(group.(fn{1}))+1:length(group.(fn{1}))+length(group.(fn{2})),1); 
    if length(fn)>2
        group3Amp=MMNdetection(length(group.(fn{1}))+ length(group.(fn{2}))+1:length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3})),1); 
        group4Amp=MMNdetection(length(group.(fn{1}))+length(group.(fn{2}))+length(group.(fn{3}))+1:length(MMNdetection),1); 
        all={group1Amp',group2Amp',group3Amp',group4Amp'};
    elseif length(fn)==2
        all={group1Amp',group2Amp'};
    elseif length(fn)==1
        all={group1Amp'};
    end
    
    for m=1:length(fn)       
        meana(m)=mean(all{1,m});
        ste(m)=std(all{1,m})/sqrt(length(all{1,m}));           
    end
    bar(1:length(fn),meana);hold on    
    errorbar(1:length(fn), meana,ste,'.k');hold on      
    g2=[];
    for l=1:length(fn)
        scatter(l*ones(size(all{1,l},2),1),all{1,l},[],'k','filled'); hold on
    end
    set(gca,'XDir','normal','YDIR','normal');
    ylabel('Amplitude (db)');
    title([Areas{a} 'mean MMN Amplitude']);    hold on;
    ax=gca;
    ax.YLabel.String = 'time(s)';
    ax.XTick=[1: length(fn)];
    ax.XTickLabel=fn';

    namef1=[ 'MMN Amplitude mean bars' Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID,'/',typeDG, filesep,gender,filesep,namef1,'.png'],fga);    
    saveas(fga,[env.outputDir,ID,'/',typeDG, filesep,gender,filesep,namef1,'.pdf'],'pdf')   

    for mn=1:length(fn)
        [hfm,pfm(mn),ksstatfm,cvfm(mn)] = kstest(all{1,mn});%normality test
    end  
    if length(fn)>2
        %create anovan
        Ya=[group1Amp;group2Amp;group3Amp;group4Amp];
        g1 = [ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);3*ones(length(group.(fn{3})),1);4*ones(length(group.(fn{4})),1)]; 
%         g2 = [ones(length(group.(fn{1})),1);2*ones(length(group.(fn{2})),1);ones(length(group.(fn{3})),1);2*ones(length(group.(fn{4})),1)]; 
        g2 = [repmat(fn{1}(1:2),length(group1Amp),1);repmat(fn{2}(1:2),length(group2Amp),1);repmat(fn{3}(1:2),length(group3Amp),1);repmat(fn{4}(1:2),length(group4Amp),1)]; 
        g3 = [repmat(fn{1}(3:4),length(group1Amp),1);repmat(fn{2}(3:4),length(group2Amp),1);repmat(fn{3}(4:5),length(group3Amp),1);repmat(fn{4}(4:5),length(group4Amp),1)]; 
%anovan        
     [pAm,tblAm,statsAm] = anovan(Ya,{g2,g3},'model','interaction','varnames',{'genotype','sex'});%g1);%
     [comparison,means,h,gnames] = multcompare(statsAm,'Dimension',[1 2]);%'genotype','by','sex');
    end
   
    [hm,pm(a),cim,statsm(a)] = ttest2(group1Amp,group2Amp);%t student
    [pMWm,hMWm,statsMWm] = ranksum(group1Amp,group2Amp);%mann whitney /ranksum
    [pMnf,hMnf,statsMnf] = ranksum(group1Amp,group3Amp,'method','approximate');%mann whitney /ranksum
    [pMnm,hMnm,statsMnm] = ranksum(group2Amp,group4Amp,'method','approximate');%mann whitney /ranksum

end
