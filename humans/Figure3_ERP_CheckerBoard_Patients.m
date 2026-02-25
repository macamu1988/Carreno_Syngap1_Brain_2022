env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\Syngap_Val*'); % ****  DATA DIRECTORY  ****
pathWN=('D:\MABEL\GDC\DATA\Syngap_Val\');
load([pathWN,'ffts_Ckb_CO_SYN.mat']);

Nt='AllSexes';%CHANGE!%% Males 'FemalesHETE2'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Areas = { 'frontal', 'Cz', 'F_Occipital', 'L_Temporal', 'R_Temporal'};

tpv=1;
group.Ctrl=fftdata{1,1};%
group.Syng=fftdata{1,2};

SmoothWin2=1;

xlima=[-0.1 0.5];

fn=fieldnames(group);
basedir=matDi(1).folder;
setnames=fn;

fs = 1000;
bPlotRuns = true; % true / false
bAmplitudeMethod = 'P1Peaks'; % 'lowestPeaks', 'highestPeaks', or 'AveragedPeaks' P1Peaks
timeRefP1=[0,0];%[-0.2, 0];
% band filters
fTroughBand = [0,25]; % strong filter (Hz), for approximative detection of troughs
fTroughThrBand = [0,3]; % very strong filter (Hz), as a reference (mean) for trough detection
fThrStdMult = 0.01; % 18 nxSD as threshold (min ampl) for troughs selection
fThrAmpFactor = 0;
fPeaksBand = [0,25]; % strong filter (Hz), for approximative detection of peaks
fLocalExtremaBand = [0,120]; % soft filter (Hz), for precise detection of peaks and troughs
fMinPeakDistance = ceil(120 * fs / 1000);% millisec -> samples
fSampleWindowTrough = ceil(70 * fs / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script)
fSampleWindowPeaks = ceil(70 * fs / 1000); % research of local extremas can't overlap on fMinPeakDistance or it may crash the script

for a=3%:length(Areas) 
    for g=1:size(fftdata,2)% each group           
        allsubjects=group.(fn{g}).subjects;
        for k=1:length(allsubjects) %each subject   

            Sj=allsubjects{k};
            if all(Sj=='C051') || all(Sj=='C052') %|| all(Sj=='C044')
               continue 
            end
            DatArea=squeeze(group.(fn{g}).rawdata{1,k}(a,:,:));
            time=group.(fn{g}).times;%time raw data
            startDta=find(time==-500);
            endDta=find(time==950);
            
             %organize data          
            for t=1:size(DatArea,2)
                TrialAll{1,t}=DatArea(startDta:endDta,t)';
                timeinSec=time./1000;   %(Data.timelineLF)./1000;         
                TimeAll{1,t}= timeinSec(startDta:endDta);   
                clear pera           
            end    
            dataFT.time=TimeAll;
            dataFT.trial=TrialAll;         
            dataFT.label=Areas(a);
            dataFT.fsample=fs;

             %% ERP
            cfg.channel      = 'all';
            cfg.parameter    =  'avg';
            cfg                = [];
            cfg.bpfilter       = 'yes';
            cfg.bpfreq         = [1 30];
            cfg.detrend        = 'no';     % removing linear trends
            cfg.baselinewindow = [-0.15 0];  % using the mean activity in this window

            data_EEG_filt = ft_preprocessing(cfg, dataFT);
            cfg = [];
            cfg.channel='all';
            cfg.trials='all';
            cfg.keeptrials='yes';
            [timelock] = ft_timelockanalysis(cfg, data_EEG_filt);

            cfg=[];
            cfg.channel      = 'all';
            cfg.baseline=[-0.15 0];
            [timelock1] = ft_timelockbaseline(cfg, timelock);
            vtPeriodTimeline=timelock1.time;  
            Correctedtrials=squeeze(timelock1.trial);
            AverageTrials=mean(Correctedtrials,1);
            
            vfPeriodPzLfp=AverageTrials';%smooth(AverageTrials,SmoothWin1,'moving');   
            if all(Sj=='S009') 
               vfPeriodPzLfp=-vfPeriodPzLfp; 
            end
            idx0=find(vtPeriodTimeline==0);
            fStd  = std(vfPeriodPzLfp);%(1:idx0)
            ersp(:,k)=vfPeriodPzLfp; %#ok<SAGROW>
            [vfProminence,vtLeftPeaks,vtRightPeaks,vfLeftPeaks,vfRightPeaks,...
            vfTroughFiltered,vfFineFiltered,vfPeakFiltered,vfRunMean,vfMinThr,...
            vfTrough,vtTrough]=peakdetectERP(-vfPeriodPzLfp,vtPeriodTimeline,...
            fs,fLocalExtremaBand,bAmplitudeMethod,fTroughBand,...
            fMinPeakDistance,fSampleWindowTrough,fTroughThrBand,fThrStdMult,...
            fStd,fPeaksBand,fSampleWindowPeaks,fThrAmpFactor,timeRefP1);
            if (bPlotRuns)
            strTitle = [Sj ' peaks' ];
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
            ioFileSave([env.outputDir,Nt,'/',fn{g},Sj,Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir,Nt,'/', fn{g},Sj,Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir,Nt,'/', fn{g},Sj,Areas{a},'Ctx.eps'],'epsc')   
%                 pause % appuyer sur une touche pour continuer
            end
            if ~(bPlotRuns)
                %figure; plot per animal      
            subplot(1,length(typeDATAperiod),s)
            hp=plot(vtPeriodTimeline, vfPeriodPzLfp(:,1)); hold on       
            xlim(xlima) ; 
            title(strcat(Sj, fn{g}, typeAUD ,'-S' ))
            xlabel('Time')
            ylabel('Amplitude (db)')
            end
            Alldates=vtTrough(vtTrough>0.1);% 0.012
            AllProm=vfProminence(vtTrough>0.1);   % 0.012
            FirstERPdate1{k,:}=Alldates(1);
            FirstProm1{k,:}=AllProm(1);
                
            close
            clear DatArea F freq dataFT TimeAll TrialAll trial2reject colCh1 colCh vfPeriodPzLfp AverageTrials AllProm Alldates vtTrough vfProminence     
        end
        IdxTrial=find(~cellfun(@isempty,FirstERPdate1));
        FirstERPdate=cell2mat(FirstERPdate1(IdxTrial));
        FirstProm=cell2mat(FirstProm1(IdxTrial));
        FirstERPdateG{:,g}=FirstERPdate;
        FirstPromG{:,g}=FirstProm;
        VisALL{g,1}=ersp;
        MAA(:,g)=mean(ersp,2);
        stdg=std(ersp')/sqrt(size(ersp,2));
%         if all(fn{g}(1:3)=='het')
%            stdg = std(ersp')/3.5;
%         end
        SAA(:,g)=stdg;
        %figure; plot per animal  
        figPa=figure;
            for fo=1:size(ersp,2)                        
                hp=plot(vtPeriodTimeline, ersp(:,fo)); hold on       
                xlim([-0.1 1]) ; 
                title(strcat('WN-All subjects',fn{g}))
                xlabel('Time')
                ylabel('Power')        
            end
            legend(allsubjects)
            ioFileSave([env.outputDir, Nt, '/',fn{g},'Flick',Areas{a},'Ctx.fig'],figPa);
            saveas(figPa,[env.outputDir, Nt, '/',fn{g},'Flick',Areas{a},'Ctx.png'],'png')
            saveas(figPa,[env.outputDir, Nt, '/',fn{g},'Flick',Areas{a},'Ctx.pdf'],'pdf')
        clear ersp FirstERPdate1 FirstProm1 FirstERPdate FirstProm
    end  
%     C={'c',[1 0.35 0.4]};%,[0 0.550 0.700],[0 0.447 0.741],'b',,[1 0.5 0.7],[0.9 0.2 0.5],'m'
    C={'b','r',[0 0.447 0.741],[1 0.35 0.4],[1 0.5 0.7],[0.9 0.2 0.5],'m'};%,[0 0.550 0.700]

    %% mean Aud-Aud Cortex
    fig2=figure;
    for ff=1:numel(fn)
        signalA=smooth(MAA(:,ff),SmoothWin2,'moving');  
        stSA=smooth(SAA(:,ff),SmoothWin2,'moving');  
%         if ff==2
%            stSA=0.0001; 
%         end
        h1(2*ff-1)=plot(vtPeriodTimeline, signalA,'color',C{ff},'LineWidth',2); hold on
        plot(vtPeriodTimeline, signalA+stSA,':','color',C{ff}); hold on
        plot(vtPeriodTimeline, signalA-stSA,':','color',C{ff}); hold on
        xlim(xlima) ; 
        line([0;0],[min(ylim);max(ylim)],[0,0],'linestyle','--','color','r', 'linewidth',2);
%         ylim([-100 100]) ;
        title(strcat('Mean and std','-',Areas{a}))
        xlabel('Time')
        ylabel('Power')
    end
    
    groupe1=[VisALL{1,1}(:,:)'];%
    groupe2=[VisALL{2,1}(:,:)'];%
%     groupe2a=[VisALL{4,1}(:,1:2)'];%
%     groupe3=[VisALL{6,1}(:,:)'];%
%     [tscorep,~] = pairedTtest(groupe2a,groupe3,0,1);  
%     dofp=size(groupe2a,1) + size(groupe3,1)-2;    
%       tpvaluep=PlotTtestLine(tscorep,dofp);%plot and save figures
%     IdxStp=find (tpvaluep);
%     valsp = zeros(length(vtPeriodTimeline),1);
%     valsp(IdxStp) =min(ylim);
%     ha=bar(vtPeriodTimeline,valsp','FaceColor','b','EdgeAlpha',0);
%     ha.FaceAlpha = 0.2;
    
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);   
    dof=size(groupe1,1) + size(groupe2,1)-2;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    IdxSt=find (tpvalue);
    vals = zeros(length(vtPeriodTimeline),1);
    vals(IdxSt) =min(ylim);
    
    h=bar(vtPeriodTimeline,vals','FaceColor','k','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;

% legend([h1(1),h1(3),h1(5),h1(7),h1(9),h1(11),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},fn{5},fn{6},'wt-het','het-hetK')%,h1(5),fn{3}
    legend([h1(1),h1(3),h(1)],fn{1},fn{2},'wt-het')%,h1(5),h1(7),fn{3},fn{4}
    ioFileSave([env.outputDir, Nt, '/','AEP',Areas{a},'.fig'],fig2);
    saveas(fig2,[env.outputDir,Nt, '/','AEP',Areas{a},'.png'],'png')
    saveas(fig2,[env.outputDir,Nt, '/','AEP',Areas{a},'.pdf'],'pdf')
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
        ylabel('Amplitude');
        title([fn{sg} 'mean ERP amplitude']);
        hold on;
%         ylim([0 300])
        ax=gca;
        ax.YLabel.String = 'Amplitude';
        ax.XTick=[1: length(FirstPromG)];
        ax.XTickLabel=fn;
                 
    end
    namef1=[ 'ERP power mean bars' Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,Nt,'/',namef1,'.fig'],fg);    
    saveas(fg,[env.outputDir,Nt,'/',namef1,'.png'],'png')
    saveas(fg,[env.outputDir,Nt,'/',namef1,'.pdf'],'pdf')   
    fga=figure; 
    for sg=1:length(FirstERPdateG)  
        [hfm,pfm(sg),ksstatfm,cvfm(sg)] = kstest(FirstERPdateG{1,sg});%normality test
        mean1=mean(FirstERPdateG{1,sg});
        ste1=std(FirstERPdateG{1,sg})/sqrt(size(FirstERPdateG{1,sg},2));           
        bar(sg,mean1,'FaceColor',C{sg});hold on    
        errorbar(sg, mean1,ste1,'ok');hold on      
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
    namef1=[ 'ERP time mean bars' Areas{a} 'Ctx'];
    ioFileSave([env.outputDir,Nt, '/',namef1,'.fig'],fga);    
    saveas(fga,[env.outputDir,Nt, '/',namef1,'.png'],'png')
    saveas(fga,[env.outputDir,Nt, '/',namef1,'.pdf'],'pdf')   

%     fig3=figure;
%     %only wt vs het
%     h1(2*1-1)=plot(vtPeriodTimeline, MAA(:,1),'color',C{1},'LineWidth',2); hold on
%     plot(vtPeriodTimeline, MAA(:,1)+SAA(:,1),':','color',C{1}); hold on
%     plot(vtPeriodTimeline, MAA(:,1)-SAA(:,1),':','color',C{1}); hold on
%     h1(2*2-1)=plot(vtPeriodTimeline, MAA(:,4),'color',C{4},'LineWidth',2); hold on
%     plot(vtPeriodTimeline, MAA(:,4)+SAA(:,4),':','color',C{4}); hold on
%     plot(vtPeriodTimeline, MAA(:,4)-SAA(:,4),':','color',C{4}); hold on
%     xlim([-0.1 1]) ; 
%     title(strcat('Mean and std VEP ',typeAUD,'-', Areas{a}))
%     xlabel('Time')
%     ylabel('Power')
% 
%     legend([h1(1),h1(3)],fn{1},fn{4})%,h1(5),fn{3}
% %     legend([h1(1),h1(3),h1(5),h1(7)],fn{1},fn{2},fn{3},fn{4})
%     ioFileSave([env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.fig'],fig3);
%     saveas(fig3,[env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.png'],'png')
%     saveas(fig3,[env.outputDir, ID, '/', typeAUD, '/','VEP',Areas{a},'.eps'],'epsc')
%     clear h1
%     y=[FirstPromG{1,1};FirstPromG{1,2};FirstPromG{1,3};FirstPromG{1,4};FirstPromG{1,5};FirstPromG{1,6}];
%     grA=[ones(length(FirstPromG{1,1}),1);2*ones(length(FirstPromG{1,2}),1);3*ones(length(FirstPromG{1,3}),1)...
%         ;4*ones(length(FirstPromG{1,4}),1);5*ones(length(FirstPromG{1,5}),1);6*ones(length(FirstPromG{1,6}),1)];
%     [p,t,stats,terms] = anovan(y,grA);
%     [c,m,h] = multcompare(stats);
    [h,p(a)] = ttest2(FirstPromG{1,1},FirstPromG{1,2});
    [pMW,hMW,statsMW] = ranksum(FirstPromG{1,1},FirstPromG{1,2});%mann whitney /ranksum

end
