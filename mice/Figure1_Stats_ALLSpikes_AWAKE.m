env = envInit();

matDi=strcat('D:\MABEL\GDC\DATA\SYN\2000_detect\SYN*');
Container=dir(matDi);
RawDataFolder='D:\MABEL\GDC\DATA\SYN\SYN*';
RawContainer=dir(RawDataFolder);
% %detection structures contains: (all times are in seconds)
% % ripple_no_overlap= All ripples that don't overlap (<30% of total
% % duration) with fast ripple [start, end, duration, frequency];
% % Fripple_no_overlap= All fast-ripples that don't overlap (<30% of total
% % duration) with ripple [start, end, duration, frequency];
% % spike_time=  all spikes dates of occurrence (one per event)
% % **isolated_Fripple= fast ripple with NO spike [start, end, duration, frequency]
% % **isolated_ripple= ripple with NO spikes [start, end, duration,
% frequency]

% % **spike_with_ripple= spikes with ripples [spike time,start ripple, end ripple,...
% % duration ripple, frequency ripple]
% % **spike_withFR= spikes with fast ripples[spike time,start ripple, end ripple,...
% % duration ripple, frequency ripple]
% % spike_without_HFO= spikes without ripples
% % **seizure_time=
group.wtM=[{'SYN054-06-03'},{'SYN056-04-02'},{'SYN062-02-01'}];%
group.heM=[{'SYN048-05-06'},{'SYN053-06-06'},{'SYN055-05-05'},{'SYN057-05-02'},{'SYN064-06-03'},];%,{'SYN063-06-02'},
group.wtF=[{'SYN058-06-01'},{'SYN059-02-01'},{'SYN069-08-02'}];%
group.heF=[{'SYN051-09-04'},{'SYN061-05-02'},{'SYN066-07-05'},{'SYN067-07-01'},{'SYN068-07-03'},{'SYN065-05-03'}];%


% group.wt=[{'SYN054-06-03'},{'SYN056-04-02'},{'SYN058-06-01'},{'SYN062-02-01'},{'SYN059-02-01'},{'SYN069-08-02'}];%
% group.het=[{'SYN048-05-06'},{'SYN053-06-06'},{'SYN055-05-05'},{'SYN057-05-02'},{'SYN064-06-03'},{'SYN051-09-04'},{'SYN061-05-02'},{'SYN066-07-05'},{'SYN067-07-01'},{'SYN068-07-03'},{'SYN065-05-03'}];%,{'SYN063-06-02'},

% group.het=[{'SYN064-06-03'},{'SYN065-05-03'},{'SYN072-06-01'},{'SYN074-05-01'},{'SYN071-05-01'}];%,,{'SYN063-06-02'}
% group.hetC=[{'SYN064-10-01'},{'SYN065-10-02'},{'SYN072-09-01'},{'SYN074-09-01'},{'SYN071-09-01'}];%,,{'SYN063-06-02'}

% group.hetV=[{'SYN071-11-01'},{'SYN072-11-01'},{'SYN074-11-01'}];%
% group.hetC=[{'SYN071-09-01'},{'SYN072-09-01'},{'SYN074-09-01'}];%
% 
% group.wtFemale=[];%
% group.hetFemale=[];%
paired=0;%1 if samples are paired, 2 if they are not

ID='male_female';%'Colinergic_Veh';% 'all';% male_female
win=1;%in seconds
FR=15;%camera frame rate
veltH=10;%velocity threshold in pixxels
Type='IMM';%periods to select: immobility (IMM) or running (RUN)
TimeTh=1;%minimum duration of the immobility or running period, in sec
fn=fieldnames(group);
maxtime=50000;%50000 for control;2500 for cholinergic

for c=1:size(fn,1)% each group    
    SwrAllI=[];
    SwfrAllI=[];
    SallAllI=[];
    for k=1:length(group.(fn{c})) %each animal 
        currentRec=group.(fn{c}){1,k};
        eta=dir(strcat(Container(c).folder,filesep,group.(fn{c}){1,k}(1:9),filesep,currentRec,'*.mat'));
        %load events to recover the vido triggers
        matevt = dir([RawContainer(1).folder,filesep,group.(fn{c}){1,k}(1:9),filesep,currentRec,'*\',currentRec,'_dates.npy']);
        im = readNPY([matevt.folder,filesep,matevt.name]);
        matevtD = dir([RawContainer(1).folder,filesep,group.(fn{c}){1,k}(1:9),filesep,currentRec,'*\',currentRec,'_Cont.npy']);
        imCont = readNPY([matevtD.folder,filesep,matevtD.name]);
        imContReal=imCont-imCont(1);
        imReal=im-imCont(1);
        %int64 to double
        imD=double(imReal);
        %convert events timestamps (in samples) in time
        EvSec=imD./20000;
        ChContainer=dir([RawContainer(1).folder,filesep,group.(fn{c}){1,k}(1:9),filesep,currentRec,'*\',currentRec,'*_evtCh.npy']);
        evtId = readNPY([ChContainer.folder,'/',ChContainer.name]);
        evtIdD=double(evtId);
        evtIdc=num2cell(evtIdD);
        idVID=find(evtIdD==3);
        VidIndx=EvSec(idVID);

        %load XY coordinates
        matXY = dir([RawContainer(1).folder,filesep,group.(fn{c}){1,k}(1:9),filesep,currentRec,'*\',currentRec,'.csv']);
        xyOri=readtable([matXY.folder,'\',matXY.name]);
        %remove artifacts
        XYoriMat= table2array(xyOri);
        trialTime=linspace(VidIndx(1,1),VidIndx(2,1),length(XYoriMat));
        [runPer,Starts,Ends,StartsEnds,Vel]=FuncRunPerVel(veltH, XYoriMat(:,1),XYoriMat(:,2), trialTime,TimeTh,FR,win,Type);
        for r=1:length(eta)               
            areaf{r,:}=eta(r).name(end-9:end-7);
            detection=load(strcat(eta(r).folder,filesep,eta(r).name));     
            if ~isempty(detection.spike_with_ripple)
                swr1=detection.spike_with_ripple(detection.spike_with_ripple(:,1)<maxtime,:);
            elseif isempty(detection.spike_with_ripple)
                swr1=detection.spike_with_ripple;
            end
            if ~isempty(detection.spike_withFR)
                swfr=detection.spike_withFR(detection.spike_withFR(:,1)<maxtime,:);
            elseif isempty(detection.spike_withFR)
                swfr=detection.spike_withFR;
            end
            if ~isempty(detection.spike_time)
                sall=detection.spike_time(detection.spike_time(:,1)<maxtime,:);
            elseif isempty(detection.spike_time)
                sall=detection.spike_time;
            end
            swr=sort([swr1;swfr]);
            for p=1:length(Starts)  
                if ~isempty(swr)
                    swrt=swr(:,1);
                    id1=(swrt>Starts(p))&(swrt<Ends(p));
                    swrPa{p,1}=swrt(id1);
                else
                    swrPa{p,1}=[];
                end
                if ~isempty(swfr)
                    swfrt=swfr(:,1);
                    id2=(swfrt>Starts(p))&(swfrt<Ends(p));
                    swfrPa{p,1}=swfrt(id2);
                else
                    swfrPa{p,1}=[];
                end
                if ~isempty(sall)
                    sallt=sall(:,1);
                    id3=(sallt>Starts(p))&(sallt<Ends(p));
                    sallPa{p,1}=sallt(id3);                
                else
                    sallPa{p,1}=[];
                end

                clear swrt swfrt sallt   
            end
            totaltime=sum(runPer)/60;
            swrPm=cell2mat(swrPa);
            swfrPm=cell2mat(swfrPa);
            sallPm=cell2mat(sallPa);
            SwrAll(1,r)=length(swrPm)/totaltime;
            SwfrAll(1,r)=length(swfrPm)/totaltime;
            SallAll(1,r)=length(sallPm)/totaltime;     
            clear swr swfr sall swrPa swfrPa sallPa swrPm swfrPm sallPm 
        end
        if all(areaf{4}=='ual')
           areaf{4}='Visual';
        end
        if all(areaf{2}=='IP_')
           areaf{2}='HIP';
        end
        if all(areaf{1}~='AUD') || all(areaf{2}~='HIP') || all(areaf{3}~='PPC')|| all(areaf{4}~='Visual')
            break
        end
        SallAllI=[SallAllI;SallAll]; 
        SwfrAllI=[SwfrAllI;SwfrAll]; 
        SwrAllI=[SwrAllI;SwrAll]; 
         clear Data evtT evtD evtDu indexforPrePDet indexforPrePDetl timeData SwrAll SwfrAll SallAll runPer XYoriMat...
             XYori EvSec imD evtIdD evtIdc VidIndx
    end

SwrAllG{:,c}=(SwrAllI);
SwfrAllG{:,c}=(SwfrAllI);
SallAllG{:,c}=(SallAllI);
clear SwrAllI SwfrAllI SallAllI 
end 
C={'b','r','g','c','b','g',[0 0.5 0],'g',[0 0.5 0]}; 
ALLS={SwrAllG,SwfrAllG,SallAllG};
ALLSName=[{'SwrAllG'},{'SwfrAllG'},{'SallAllG'}];
%stats for all Spikes with fast ripples 
for tos=1:length(ALLS)
    g2=[];
    g3=[];
    g4=[];
    AllspikesAreas=[];
    for a=1:length(areaf) %areas
        AllspikesA=[];
        IdANova3=[];
        g2a=[];
        g3a=[];
        g4a=[];
        fig1 = figure;

        for g=1:size(ALLS{tos},2)%group
            AllspikesA=[AllspikesA;ALLS{tos}{1,g}(:,a)];  
            IdANova3=[IdANova3;ones(length(ALLS{tos}{1,g}(:,a)),1)*g];
            g2a=[g2a;repmat(fn{g}(1:2),length(ALLS{tos}{1,g}(:,a)),1)];
            g3a=[g3a;a*ones(length(ALLS{tos}{1,g}(:,a)),1)];
            g4a=[g4a;repmat(fn{g}(end),length(ALLS{tos}{1,g}(:,a)),1)];
            mean1=nanmean(ALLS{tos}{1,g}(:,a));
            Meanall(a,g)=nanmean(ALLS{tos}{1,g}(:,a));
            ste1=nanstd(ALLS{tos}{1,g}(:,a))/sqrt(length(ALLS{tos}{1,g}(:,a)));
            SAAall(a,g)=ste1;
            [hk,pkb(a,g),ksstatk,cvkb(a)] = kstest(ALLS{tos}{1,g}(:,a));
            h1(2*g-1)=bar(g,mean1,'FaceColor',C{g});hold on    
            errorbar(g,mean1,ste1,'.k');hold on  
            idff=ones(length(ALLS{tos}{1,g}(:,a)),1)*g;
            plot(idff,ALLS{tos}{1,g}(:,a),'.','MarkerSize', 15,'Color','k')  
            scatter(idff,ALLS{tos}{1,g}(:,a),[],'k','filled'); hold on
        end
        if tos==3
           ylim([0 40]); 
        end
        if paired==1
            for aa=1:length(ALLS{tos}{1,g}(:,a))
                eachAnimalval(aa,:)=[ALLS{tos}{1,1}(aa,a),ALLS{tos}{1,2}(aa,a)];
            end
            plot([1:size(eachAnimalval,2)],eachAnimalval','-o','MarkerSize', 10,'Color','k')                 
        end
        title(strcat(ALLSName{tos},areaf{a}));
        ax=gca;
        ax.YLabel.String = 'events (evt/min)';
        ax.XTick=[1 2];% 3 4 
        ax.XTickLabel=[fn(1),fn(2)];%,fn(3),fn(4)
    %     legend([h1(1),h1(3),h1(5),h1(7)],fn{1},fn{2},fn{3},fn{4})%,h1(9),h1(11),fn{5},fn{6}
%         ylim([0 1.5])        
        ioFileSave([env.outputDir, ID, '/', ALLSName{tos}, '/', ALLSName{tos},areaf{a},'.fig'],fig1);
        saveas(fig1,[env.outputDir, ID, '/', ALLSName{tos}, '/', ALLSName{tos},areaf{a},'.png'],'png')
        saveas(fig1,[env.outputDir, ID, '/', ALLSName{tos}, '/', ALLSName{tos},areaf{a},'.eps'],'epsc')

        ALLS{tos}{1,2}(:,a)
        AllspikesAreas=[AllspikesAreas;AllspikesA];
        g2 = [g2;g2a]; 
        g3 = [g3;g3a]; 
        g4 = [g4;g4a]; 
        if length(fn)>2
            [ps,ts{a},statss,termss] = anovan(AllspikesA,{g2a,g4a},'model',2,'varnames',{'genotype','sex'});
            [comparisons{a},meanss,hs,gnamess] = multcompare(statss, 'Dimension',[1 2],'CType','lsd'  ); % 
        end
%         [httfem(a),pttfem(a),ee,stats(a)]=ttest(ALLS{tos}{1,1}(:,a),ALLS{tos}{1,2}(:,a));
%         [psr,hsr,statssr] = signrank(ALLS{tos}{1,1}(:,a),ALLS{tos}{1,2}(:,a))
%         [httfem2(a),pttfem2(a),ee,stats2(a)]=ttest2(ALLS{tos}{1,3}(:,a),ALLS{tos}{1,4}(:,a));
        clear h1
    end

%     [pAm,tblAm,statsAm] = anovan(AllspikesAreas,{g2,g3,g4},'model',2,'varnames',{'genotype','areas','sex'});%g1);%
%     [comparison,means,h,gnames] = multcompare(statsAm);   
end
