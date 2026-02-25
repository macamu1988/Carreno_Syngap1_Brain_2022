env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'Visual'};%,'Visual','PPC','AUD'
SmoothWin1=1;
%awake
group.wtFemES=[{'SYN069-02'},{'SYN047-05'},{'SYN050-05'},{'SYN058-07'},{'SYN059-07'},{'SYN062-05'},];%];%];%
% % group.wtFemDI=[{'SYN047-07'},{'SYN050-02'},{'SYN058-08'},{'SYN059-05'},{'SYN062-04'},{'SYN069-05'}];%];%
% % group.wtFemDiE=[];%{'SYN047-10'},{'SYN050-08'},{'SYN058-09'},{'SYN059-10'}];%
% % group.wtFemDiK=[];%{'SYN050-10'},{'SYN058-11'},{'SYN059-13'}];%
% 
group.hetFemES=[{'SYN070-02'},{'SYN060-07'},{'SYN066-02'},{'SYN051-05'},{'SYN067-09'},{'SYN068-03'}];%];%];%{'SYN051-04'}
% % group.hetFemDI=[{'SYN051-06'},{'SYN061-04'},{'SYN066-06'},{'SYN067-04'},{'SYN068-04'},{'SYN070-12'}];%
% % group.hetFemDIE=[];%{'SYN051-08'}];%
% % group.hetFemK=[];%{'SYN051-10'}];%
% 
group.wtMale=[{'SYN049-06'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},];%
% % group.wtMaleE=[{'SYN052-05'},{'SYN054-07'},{'SYN056-05'}];%,
% % group.wtMaleK=[{'SYN052-06'},{'SYN054-09'},{'SYN056-07'}];%
group.hetMale=[{'SYN053-04'},{'SYN057-03'},{'SYN048-02'},{'SYN063-07'},{'SYN064-04'}];
% % group.hetMaleE=[{'SYN053-07'},{'SYN057-06'}];
% % group.hetMaleK=[{'SYN053-09'},{'SYN057-08'},{'SYN048-06'}];

% group.wtMale=[{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-11'},{'SYN050-05'},{'SYN058-07'},{'SYN059-07'},{'SYN069-03'},{'SYN062-08'}];%
% group.hetMale=[{'SYN057-03'},{'SYN053-04'},{'SYN048-03'},{'SYN063-07'},{'SYN064-04'},{'SYN061-05'},{'SYN051-05'},{'SYN066-04'},{'SYN067-09'},{'SYN068-03'},{'SYN070-03'}];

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
end
basedir=matDi(1).folder;
setnames=fn;
Ttms=[-500 2000];
Ts=Ttms/1000;
fs = 2000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks
timeRefP1=[0,0];%[-0.2, 0];
% band filters
fTroughBand = [0,35]; % strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,3]; % very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.18; % nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,35]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,130]; % soft filter (Hz), for precise detection of peaks and troughs
fMinPeakDistance = ceil(50 * fs / 1000);% millisec -> samples
fSampleWindowTrough = ceil(10 * fs / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script)
fSampleWindowPeaks = ceil(10 * fs / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script
timeRef='timeline';
timeRef1='timelineHF';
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
        ChaStr='L5';
        ChaStr2='L4'; %if there is no channel 5 look for channel 4
    end
    for g=1:size(fn,1)% each group   
        vfPeriodPzLfp=[];
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){1,k}(1:6);
            nameprocesfile='Process_FastFlickLight.mat';% 'Process_SteadyState.mat' 'Process_FastFlickLight.mat'
            typeDATAperiod='DATAperiods40Hz';%%  7_5 12_5 6 12 20 40 80 25 50 CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
%             nameprocesfile='Process_SteadyState.mat';% 'Process_ERPLeBlanc' 'Process_SteadyState.mat'
%             typeDATAperiod='DATAperiods10Hz';%% CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
            typeAUD=typeDATAperiod(12:end);
            
            typeAUDSS=15;%7.5;%40;%
            durStim=1.5;%1;%

            matD = dir(strcat(matDi(1).folder,'/',group.(fn{g}){1,k}(1:9),'/',group.(fn{g}){1,k}(1:end-3),'*/',group.(fn{g}){1,k}(1:end-3),'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            St=5;    %type of stimuli          
            DatArea=Data.(Areas{a});
            
            TF = isfield(Data,timeRef);
            if TF==1
                timeRefa=timeRef;
            else
                timeRefa=timeRef1;
            end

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
                        
            for h=1:length(DatArea{5,2}.(typeDATAperiod))
                pera=[Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}'];                   
                startDta=find(Data.(timeRefa)==Ttms(1));
                endDta=find(Data.(timeRefa)==Ttms(2));
                TrialAll{1,h}=pera(startDta:endDta);
                timeinSec=(Data.(timeRefa))./1000;   %(Data.timelineLF)./1000;         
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
            cfg = [];
            cfg.channel='all';
            cfg.trials='all';
            cfg.keeptrials='yes';
            [timelock] = ft_timelockanalysis(cfg, dataFT);
            cfg=[];
            cfg.baseline=[Ts(1) 0];
            cfg.baselinetype = 'relative';
            [timelock] = ft_timelockbaseline(cfg, timelock);
            vtPeriodTimeline=timelock.time;  
            Correctedtrials=squeeze(timelock.trial);
            AverageTrials=mean(Correctedtrials,1);
            vfPeriodPzLfp=smooth(AverageTrials,SmoothWin1,'moving');  
            if all(arCh=='Vis')
                if  all(animal(1:6)=='SYN052') 
                    vfPeriodPzLfp=-vfPeriodPzLfp;
                end
            end
            idx0=find(vtPeriodTimeline==0);
            fStd  = std(vfPeriodPzLfp(1:idx0));
            ersp(:,k)=vfPeriodPzLfp; %#ok<SAGROW>
            [vfProminence,vtLeftPeaks,vtRightPeaks,vfLeftPeaks,vfRightPeaks,...
            vfTroughFiltered,vfFineFiltered,vfPeakFiltered,vfRunMean,vfMinThr,...
            vfTrough,vtTrough]=peakdetectERP(vfPeriodPzLfp,vtPeriodTimeline,...
            fs,fLocalExtremaBand,bAmplitudeMethod,fTroughBand,...
            fMinPeakDistance,fSampleWindowTrough,fTroughThrBand,fThrStdMult,...
            fStd,fPeaksBand,fSampleWindowPeaks,fThrAmpFactor,timeRefP1);
            if (bPlotRuns)
            strTitle = [animal ' peaks' typeAUD];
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
            title(strcat(animal, fn{g}, typeAUD ,'-S' ))
            xlabel('Time')
            ylabel('Amplitude (db)')
            end
            Alldates=vtTrough(vtTrough>0.001);
            AllProm=vfProminence(vtTrough>0.001);   
%             FirstERPdate(k,:)=Alldates(1);
%             FirstProm(k,:)=AllProm(1);
%             pause
            close
            clear F freq dataFT TimeAll TrialAll trial2reject colCh1 colCh vfPeriodPzLfp AverageTrials AllProm Alldates vtTrough vfProminence     
        end
%         FirstERPdateG{:,g}=FirstERPdate;
%         FirstPromG{:,g}=FirstProm;
        VisALL{g,1}=ersp;
        MAA(:,g)=mean(ersp,2);
        stdg=std(ersp')/sqrt(size(ersp,2));
        SAA(:,g)=stdg;
        %figure; plot per animal  
        figPa=figure;
            for fo=1:size(ersp,2)         
                
                hp=plot(vtPeriodTimeline, ersp(:,fo)); hold on       
                xlim([-0.05 Ts(2)]) ; 
                title(strcat('DG',typeAUD,'Hz-All subjects',fn{g}))
                xlabel('Time')
                ylabel('Power')        
            end
            legend(group.(fn{g}))
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/',fn{g},'Flick',Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',fn{g},'Flick',Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, ID, '/', typeAUD, '/',fn{g},'Flick',Areas{a},'Ctx.eps'],'epsc')
%         clear ersp FirstERPdate FirstProm
    end  
%     C={'c',[1 0.35 0.4]};%,[0 0.550 0.700],[0 0.447 0.741],'b',,[1 0.5 0.7],[0.9 0.2 0.5],'m'
    C={'c',[0.18, 0.61, 0.93],'b',[1 0.35 0.4],[1 0.5 0.7],[0.9 0.2 0.5],'m'};%,[0 0.550 0.700]
    %create the tone sequence
    intervalT=1/typeAUDSS;
    trainStim=0:intervalT:durStim;%1.5
    stimsec=ones(length(trainStim),1);
% 
    %% mean Aud-Aud Cortex
    fig2=figure;
    for ff=1:numel(fn)
        subplot(numel(fn),1,ff)
        signalA=MAA(:,ff);  
        stSA=SAA(:,ff);  
%         if ff==2
%             stSA=1;
%         end
        h1(2*ff-1)=plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
        plot(vtPeriodTimeline, signalA+stSA,':','color',C{ff}); hold on
        plot(vtPeriodTimeline, signalA-stSA,':','color',C{ff}); hold on
        xlim([-0.05 1.5]) ; %
        ylim([-150 150]) ;
        P1=stimsec.*max(ylim);
        p1 = [trainStim',P1];                         % First Points
        p2 = [trainStim',P1-10];                         % Second Points'MaxHeadSize',0.05
        dp = p2-p1;                         % Difference
        quiver(p1(:,1),p1(:,2),dp(:,1),dp(:,2),0,'Color','r','LineWidth',2,'ShowArrowHead','off');
        title(fn(ff))
        xlabel('Time')
        ylabel('Power')
    end
%     legend([h1(1),h1(3),h1(5)],fn{1},fn{2},fn{3})
    ioFileSave([env.outputDir, ID, '/', typeAUD, '/',gender,'AEP',Areas{a},'.fig'],fig2);
    saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/',gender,'AEP',Areas{a},'.png'],'png')
    saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/',gender,'AEP',Areas{a},'.eps'],'epsc')
    clear h1
    fg=figure; 
    for sg=1:length(FirstPromG)  
        
        mean1=mean(FirstPromG{1,sg});
        ste1=std(FirstPromG{1,sg})/sqrt(size(FirstPromG{1,sg},2));           
        bar(sg,mean1,'FaceColor',C{sg});hold on    
        errorbar(sg, mean1,ste1,'ok');hold on      
        for l=1:size(FirstPromG{1,sg},2)
            scatter(sg*ones(size(FirstPromG{1,sg}(:,l),1),1),FirstPromG{1,sg}(:,l),[],'k','filled');hold on      
        end
        set(gca,'XDir','normal','YDIR','normal');
        ylabel('Amplitude (db)');
        title([fn{sg} 'mean ERP amplitude']);
        hold on;
%         ylim([0 300])
        ax=gca;
        ax.YLabel.String = 'Amplitude';
        ax.XTick=[1: length(FirstPromG)];
        ax.XTickLabel=fn;
                 
    end
    namef1=[ 'ERP power mean bars' gender, typeAUD Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,ID,'/',typeAUD,'/',namef1,'.fig'],fg);    
    saveas(fg,[env.outputDir,ID,'/',typeAUD,'/',namef1,'.png'],'png')
    saveas(fg,[env.outputDir,ID,'/',typeAUD,'/',namef1,'.eps'],'epsc')   
%     y=[FirstPromG{1,1};FirstPromG{1,2};FirstPromG{1,3};FirstPromG{1,4};FirstPromG{1,5};FirstPromG{1,6}];
%     grA=[ones(length(FirstPromG{1,1}),1);2*ones(length(FirstPromG{1,2}),1);3*ones(length(FirstPromG{1,3}),1)...
%         ;4*ones(length(FirstPromG{1,4}),1);5*ones(length(FirstPromG{1,5}),1);6*ones(length(FirstPromG{1,6}),1)];
%     [p,t,stats,terms] = anovan(y,grA);
%     [c,m,h] = multcompare(stats);
    [h,p] = ttest2(AUDPeaks{1,1},AUDPeaks{4,1});

end
