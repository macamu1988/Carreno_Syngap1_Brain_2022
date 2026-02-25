env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';%'SYN';
Areas={'AUD'};%,'Visual','PPC' AUD
typeDATAperiod='DATAperiods40Hz';%% CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
Indexhz = strfind(typeDATAperiod,'Hz');
typeAUD=typeDATAperiod(12:Indexhz-1);
freqAud=str2double(typeDATAperiod(12));
if freqAud==3 || freqAud==6
    timeRef='timelineLF';
    toi=0:0.01:5;
    foi=0:0.01:50;
    xlimits=[0 5];
    ylimits=[2 20];
    wid=7;
    cax=[0.2 0.8];
    T1=0.5;
    T2=5;
    Tt1=-2;
    Tt2=6;
    if freqAud==3
        WantFreq=[2 4];
    end
    if freqAud==6
        WantFreq=[5 7];
    end
end
if freqAud==1 || freqAud==4
    timeRef='timelineHF';
    toi=-0.5:0.005:2;
    foi=2:0.5:100;
    xlimits=[-0.1 1.2];%    xlimits=[-0.1 1.5];

    cax=[0.15 0.6];
    T1=0.1;
    T2=0.9;
    Tt1=-0.5;
    Tt2=2;
    if freqAud==1 
        wid=7;
        WantFreq=[9 11];
        ylimits=[0 40];
    end
    if freqAud==4 
        wid=15;
        WantFreq=[38 42];
        ylimits=[0 100];
    end
end
trueFreq=[num2str(typeAUD),'Hz'];
%awake
group.wtFemES=[{'SYN047-11'},{'SYN050-05'},{'SYN058-02'},{'SYN059-08'},{'SYN062-05'},{'SYN069-08'}];%];%];%
% group.wtFemDI=[{'SYN047-07'},{'SYN050-02'},{'SYN058-08'},{'SYN059-05'},{'SYN062-04'},{'SYN069-05'}];%];%
% group.wtFemDiE=[];%{'SYN047-10'},{'SYN050-08'},{'SYN058-09'},{'SYN059-10'}];%
% group.wtFemDiK=[];%{'SYN050-10'},{'SYN058-11'},{'SYN059-13'}];%

group.hetFemES=[{'SYN051-05'},{'SYN061-07'},{'SYN066-04'},{'SYN067-10'},{'SYN068-03'},{'SYN070-11'}];%];%];%{'SYN051-04'}
% group.hetFemDI=[{'SYN051-06'},{'SYN061-04'},{'SYN066-06'},{'SYN067-04'},{'SYN068-04'},{'SYN070-12'}];%
% group.hetFemDIE=[];%{'SYN051-08'}];%
% group.hetFemK=[];%{'SYN051-10'}];%

group.wtMale=[{'SYN054-03'},{'SYN056-01'},{'SYN052-03'},{'SYN049-02'},{'SYN046-08'}];%
% group.wtMaleE=[{'SYN054-07-02'},{'SYN056-05-02'},{'SYN052-05-02'},{'SYN049-06-01'}];%
% group.wtMaleK=[{'SYN054-09-02'},{'SYN056-07-02'},{'SYN052-06-02'}];%
group.hetMale=[{'SYN064-04'},{'SYN048-03'},{'SYN057-02'},{'SYN063-03'},{'SYN055-04'}];%;%];{'SYN065-03-01'}
% group.hetMaleE=[{'SYN048-06-01'},{'SYN055-06-02'},{'SYN057-06-02'}];
% group.hetMaleK=[{'SYN048-07-01'},{'SYN055-08-02'},{'SYN057-08-02'},];

% group.wt=[{'SYN054-03'},{'SYN056-01'},{'SYN052-03'},{'SYN049-02'},{'SYN046-08'},{'SYN047-11'},{'SYN050-05'},{'SYN058-02'},{'SYN059-08'},{'SYN062-05'},{'SYN069-08'}];%
% group.het=[{'SYN064-04'},{'SYN048-03'},{'SYN057-02'},{'SYN063-03'},{'SYN055-04'},{'SYN051-05'},{'SYN061-07'},{'SYN066-04'},{'SYN067-10'},{'SYN068-03'},{'SYN070-11'}];%;%];{'SYN065-03-01'}

% group.het=[{'SYN063-03'},{'SYN064-04'},{'SYN066-04'},{'SYN067-10'},{'SYN061-07'}];%;%];,{'SYN065-06'}
% group.hetC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN067-13'},{'SYN061-10'}];%,{'SYN065-09'}
% group.wt=[{'SYN047-11'},{'SYN050-06'},{'SYN058-02'},{'SYN059-03'},{'SYN062-02'},{'SYN069-02'},{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];

% group.WTtsc=[{'TSC008-01'},{'TSC014-01'},{'TSC001-01'},{'TSC005-01'},{'TSC004-01'},{'TSC009-01'}];%,
% group.HETtsc=[{'TSC012-01'},{'TSC015-01'},{'TSC006-01'},{'TSC011-01'},{'TSC013-01'},{'TSC016-01'},];%,{'TSC007-01'},,{'TSC019-01'}
% group.KOtsc=[{'TSC010-01'},{'TSC002-01'},{'TSC003-01'}];

% group.Ctrl=[{'HIP013-02'},{'HIP015-01'},{'HIP016-01'},{'HIP017-01'}];%-01'
% group.HypV=[{'HIP001-02'},{'HIP002-02'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-01'}];%,
% group.HypLM=[{'HIP012-01'},{'HIP003-01'},{'HIP004-01'},{'HIP005-01'},{'HIP006-01'},{'HIP011-01'},{'HIP014-02'}];%
% group.HypV=[{'HIP001-02'},{'HIP007-02'},{'HIP008-02'},{'HIP009-01'},{'HIP010-01'}];%,,{'HIP002-02'},
% group.HypLM=[{'HIP003-01'},{'HIP005-01'},{'HIP006-01'}];%,,{'HIP004-01'},

pair=0;% 1 if paired samples, 0 if not
CGG=[{'het'}];%  {'wtvshet'}  {'wtFem'},{'hetFem'},{'wtMale'},{'hetMale'}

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
if all(ID=='TSC') 
    gender='male';   
end
if all(ID=='HIP') 
    gender='all';   
end
fs=2000;
ChaStr='L5';
for a=1:length(Areas) 
    for g=1:size(fn,1)% each group          
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k}(1:9);
            nameprocesfile='Process_SteadyState.mat';% 'Process_PreCHIRP_0100.mat'
            matD = dir(strcat(matDi(1).folder,'/',group.(fn{g}){1,k}(1:end),'/**/',group.(fn{g}){1,k}(1:end),'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            St=5;    %type of stimuli          
            DatArea=Data.(Areas{a});
            cellfind = @(string)(@(cell_contents)(strcmp(string,cell_contents)));
            ChIsL=cellfun(cellfind(ChaStr),DatArea);
            [rowCh,colCh]=find(double(ChIsL));
            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            rejnameVar=strcat('rejected_trials_',typeAUD,'Hz');
%             trial2reject=Data.(rejnameVar)
            for h=1:length(DatArea{5,2}.(typeDATAperiod))
                  pera=[Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}'];                   
%                 if any(h==trial2reject)
%                     continue
%                 end
%                 pera=[];
%                 chInfo=[];
%                 for cI=2:size(DatArea,2)
%                     pera=[pera;Data.(Areas{a}){St,cI}.(typeDATAperiod){1,h}'];                   
%                     chInfo{1,cI}=num2str(Data.(Areas{a}){2,cI});
%                 end
                timI1=find((Data.(timeRef))./1000==Tt1);   %(Data.timelineLF)./1000;    
                timI2=find((Data.(timeRef))./1000==Tt2);   %(Data.timelineLF)./1000;    
                timo=(Data.(timeRef))./1000;
                TrialAll{1,h}=pera(timI1:timI2);
                TimeAll{1,h}=timo(timI1:timI2);   %(Data.timelineLF)./1000;       
                
            end
            IdxTrial=find(~cellfun(@isempty,TrialAll));
            dataFT.time=TimeAll(IdxTrial);
            dataFT.trial=TrialAll(IdxTrial);         
            dataFT.label=chInfo;
            dataFT.fsample=fs;
             %% ITC
            cfg = [];
            cfg.method = 'wavelet';
            cfg.toi    = toi;
            cfg.width = wid;
            cfg.output = 'fourier';
%             cfg.foilim      = [0.5 100];      
            cfg.foi = foi;      
            cfg.pad='nextpow2';

            freq = ft_freqanalysis(cfg, dataFT);
                        
            % make a new FieldTrip-style data structure containing the ITC
            % copy fields from ft_freqanalysis output
            itc = [];
            itc.label     = freq.label;
            itc.freq      = freq.freq;
            itc.time      = freq.time;
            itc.dimord    = 'chan_freq_time';

            F = freq.fourierspctrm;   % copy the Fourier spectrum
            N = size(F,1);           % number of trials
            cfg = [];

            % compute inter-trial phase coherence (itpc) 
            itc.itpc      = F./abs(F);         % divide by amplitude  
            itc.itpc      = sum(itc.itpc,1);   % sum angles
            itc.itpc      = abs(itc.itpc)/N;   % take the absolute value and normalize
            itc.itpc      = squeeze(itc.itpc); % remove the first singleton dimension

            channel=colCh-1;
            if size(itc.itpc,3)>1
                itcsub=squeeze(itc.itpc(channel,:,:));
            end
            if size(itc.itpc,3)==1
                itcsub=itc.itpc;
            end
            itcFT(k,:,:)=itcsub;
            freqs=itc.freq;
            times=itc.time;
            [Mt1,It1]=min(abs(times - (T1)));
            [Mt2,It2]=min(abs(times - (T2)));
            [Mf1,If1]=min(abs(freqs - (WantFreq(1))));
            [Mf2,If2]=min(abs(freqs - (WantFreq(2))));
            freaqW=nanmean(itcsub(If1:If2,It1:It2));
            ersFraqWAll{g,:}(k,:)=nanmean(freaqW);  
            fig2=figure;
            imagesc(times, freqs,itcsub); 
            axis xy
            xlim(xlimits) ;
            ylim(ylimits) ;    
            caxis(cax)
            title(strcat('inter-trial phase coherence',animal,'-',Areas{a},'Ctx',DatArea{St,1}{1,1}))
            line([0;0],[0;100],[0,0],'linestyle','--','color','r', 'linewidth',2);
            xlabel('Time')
            ylabel('Frequency(Hz)')
            c=colorbar;
            c.Label.String = 'Coherence idx';
            colormap(jet)
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/', gender '/'  fn{g}, animal,'_itpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},typeAUD,'.png'],fig2);   
            saveas(fig2,[env.outputDir, ID, '/', typeAUD, '/', gender '/'  fn{g},animal,'_itpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},typeAUD,'.pdf'],'pdf')
            clear F freq dataFT itc TimeAll TrialAll Data
            close 
        end
        itcALL{g,:,:}=itcFT;  
        meanitc=mean(itcFT,1);
        rmeanITC=squeeze(meanitc);

        figmeanitc=figure;
        imagesc(times,freqs,rmeanITC);
        set(gca,'XDir','normal','YDIR','normal');
        xlim(xlimits) ;
        ylim(ylimits) ; 
        caxis(cax)%color map limits
        ylabel('Frequences (Hz)');
        xlabel('Temps (s)');
        title(['ITC mean - SS' typeAUD ID fn{g} Areas{a} 'Ctx']);
        hold on;
        line([0;0],[0;100],[5,5],'linestyle','--','color','r');
        c=colorbar;
        c.Label.String = 'Coherence idx';
        colormap(jet)
        namef1=[ ID '/' typeAUD '/' gender '/' fn{g} 'ITC mean - SS' typeAUD '-' Areas{a}];
        ioFileSave([env.outputDir,namef1,'.fig'],figmeanitc);    
        saveas(figmeanitc,[env.outputDir,namef1,date,'.png'],'png')
        saveas(figmeanitc,[env.outputDir,namef1,date,'.pdf'],'pdf')
        clear  itcFT
    end
       % stats
    C={'b','r','g',[0 0.447 0.741],'m',[0 0.550 0.700],[1 0.5 0.7],[1 0.35 0.4],[0.9 0.2 0.5]};%
    %% Paired Plots
    figERP=figure;
    for ga=1:length(fn)      
        mean2r(ga)=mean(ersFraqWAll{ga,1});
        ste2r(ga)=std(ersFraqWAll{ga,1})/sqrt(size(ersFraqWAll{ga,1},1));
        AllVals{ga}=ersFraqWAll{ga,1};
        bar(ga,mean(ersFraqWAll{ga,1}),'FaceColor',C{ga});hold on   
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
    title('mean ITC')
    ax=gca;
    ax.YLabel.String = 'mean ITC';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=fn;
    namef1=[ 'Mean bars SS - Paired' typeAUD '-' Areas{a}];
    ioFileSave([env.outputDir,ID,'/',typeAUD,'/',gender, '/',namef1,'.png'],figERP);    
    saveas(figERP,[env.outputDir,ID,'/',typeAUD,'/',gender, '/',namef1,'.pdf'],'pdf')
    

        %Mean bars wt vs het
    figMf=figure;
    M1=[];
    for ag=1:length(fn)
        M1=[M1;ersFraqWAll{ag,1}];
        meanWTHET=mean(ersFraqWAll{ag,1});
        steWTHET=std(ersFraqWAll{ag,1})/sqrt(length(ersFraqWAll{ag,1}));
        bar(ag,meanWTHET,'FaceColor',C{ag});hold on    
        errorbar(ag,meanWTHET,steWTHET,'.k');hold on 
        plot([ag*ones(length(ersFraqWAll{ag,1}),1)],[ersFraqWAll{ag,1}],'o','MarkerSize', 7,'Color','k', 'MarkerFaceColor', 'k'); hold on        
    end
    title(strcat('WT vs HET mean itc at', trueFreq))
    ax=gca;
    ax.YLabel.String = 'mean itc ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];

    namef1=[ ID '/' typeAUD '/' gender '/' 'Mean bars - SS' typeAUD '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf);    
    saveas(figMf,[env.outputDir,namef1,'.pdf'],'pdf')
         %test normality
    for m=1:length(fn)      
        meanWTHET(m)=mean(ersFraqWAll{m,1});
        steWTHET(m)=std(ersFraqWAll{m,1})/sqrt(length(ersFraqWAll{m,1}));
        [hf1,pf1(m),ksstatf1,cvf1(m)] = kstest(ersFraqWAll{m,1});%normality test
    end 
    
    if length(fn)==4
        Yap=M1';
        g1pa = [ones(length(ersFraqWAll{1,1}),1);2*ones(length(ersFraqWAll{2,1}),1);...
            3*ones(length(ersFraqWAll{3,1}),1);4*ones(length(ersFraqWAll{4,1}),1)]; 
        g1p = [repmat(fn{1}(1:2),length(ersFraqWAll{1,1}),1);repmat(fn{2}(1:2),length(ersFraqWAll{2,1}),1);...
            repmat(fn{3}(1:2),length(ersFraqWAll{3,1}),1);repmat(fn{4}(1:2),length(ersFraqWAll{4,1}),1)]; 
        g2p = [repmat(fn{1}(3:4),length(ersFraqWAll{1,1}),1);repmat(fn{2}(4:5),length(ersFraqWAll{2,1}),1);...
            repmat(fn{3}(3:4),length(ersFraqWAll{3,1}),1);repmat(fn{4}(4:5),length(ersFraqWAll{4,1}),1)]; 
        g3p = [repmat('S1',length(M1),1);repmat('S2',length(M1),1)];
        [pAp,tblAp,statsAp] = anovan(Yap,{g1p,g2p},'model',2,'varnames',{'genotype','sex'});%(Yap,g1pa); {g1p,g2p},'model',2,'varnames',{'genotype','sex'}
        [comparisonp,meansp,hp,gnamesp] = multcompare(statsAp,'Dimension',[1 2]);
        [pApa,tblApa,statsApa] = anovan(Yap,g1pa); 
        [comparisonpa,meanspa,hpa,gnamespa] = multcompare(statsApa);

    end
    %stats for only two groups
%     [ha,pa,cia,statsa]=ttest(ersFraqWAll{2,1},ersFraqWAll{1,1}(1:3));
    [hb,pb,cib,statsb]=ttest(ersFraqWAll{1,1},ersFraqWAll{2,1});
    [hbm,pbm,cibm,statsbm]=ttest2(ersFraqWAll{1,1},ersFraqWAll{3,1});
    [pMW,hMW,statsMW] = ranksum(ersFraqWAll{2,1},ersFraqWAll{3,1});
           % stats
    % GROUPE1 - GORUPE2 -> Pour le teste t
    titlestr=[ ID '/' typeAUD '/' gender '/'  Areas{a} ];
    dof=length(group.(fn{1})) + length(group.(fn{2})); %degrees of freedom 
    [tscore,~] = indepTtest(itcALL{2,:,:},itcALL{1,:,:},0,1);    
    log=0;
    PlotTtestTFS(tscore,times,freqs,dof,fn{1},fn{2},titlestr,env,xlimits,ylimits,log);%plot and save figures
    
    dof1=length(group.(fn{1})) + length(group.(fn{3})); %degrees of freedom 
    [tscore1,~] = indepTtest(itcALL{1,:,:},itcALL{3,:,:},0,1);    
    PlotTtestTFS(tscore1,times,freqs,dof1,fn{1},fn{3},titlestr,env,xlimits,ylimits,log);%plot and save figures
    
    dof2=length(group.(fn{3})) + length(group.(fn{4}))-2; %degrees of freedom 
    [tscore2,~] = indepTtest(itcALL{3,:,:},itcALL{4,:,:},0,1);    
    PlotTtestTFS(tscore2,times,freqs,dof2,fn{3},fn{4},titlestr,env,xlimits,ylimits);%plot and save figures
    
    dof3=length(group.(fn{2})) + length(group.(fn{4}))-1; %degrees of freedom 
    [tscore3,~] = indepTtest(itcALL{2,:,:},itcALL{4,:,:},0,1);    
    PlotTtestTFS(tscore3,times,freqs,dof3,fn{2},fn{4},titlestr,env,xlimits,ylimits);%plot and save figures
    

end