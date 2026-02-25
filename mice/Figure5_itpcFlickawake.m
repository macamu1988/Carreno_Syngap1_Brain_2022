env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'Visual'};%,,'PPC','AUD','HIP'
nameprocesfile='Process_FastFlickLight.mat';% 'Process_PreCHIRP_0100.mat'
typeDATAperiod='DATAperiods20Hz';%%  7_5 12_5 6 12 20 40 80 25 50 CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
Indexhz = strfind(typeDATAperiod,'Hz');
typeAUD=typeDATAperiod(12:Indexhz-1);
freqAud=str2double(typeDATAperiod(12));
timeRef='timeline';
timeRef1='timelineHF';
if freqAud==1 || freqAud==6 || freqAud==7
    toi=-0.5:0.01:4;
    xlimits=[-0.1 3.5];
    ylimits=[0 50];
    wid=7;
    cax=[0.15 0.7];
    T1=0;
    T2=3;
    if freqAud==1
        WantFreq=[4 6];
        trueFreq='5Hz';
        cax=[0.15 0.9];
    end
end
if  freqAud==2 || freqAud==4 || freqAud==5
    toi=-0.5:0.01:2;
    xlimits=[-0.1 1.5];%    
    ylimits=[3 40];
    wid=6;
    T1=0;
    T2=1;
    if freqAud==2
        WantFreq=[6 10];
        trueFreq='8Hz';
    end
    if freqAud==4
        WantFreq=[13 17];
        trueFreq='15Hz';
    end
end
if   freqAud==8 
    toi=-0.5:0.005:2;
    xlimits=[-0.1 1.5];%    xlimits=[-0.1 1.5];
    ylimits=[0 50];
    wid=15;
    cax=[0.1 0.4];
    WantFreq=[28 33];
    T1=0;
    T2=1.4;
    trueFreq='30Hz';
end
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

%Fast Flicker
% group.wt=[{'SYN049-06'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN069-02'},{'SYN047-05'},{'SYN050-05'},{'SYN058-07'},{'SYN059-07'},{'SYN062-05'},];%];%];%
% group.het=[{'SYN053-04'},{'SYN057-03'},{'SYN048-02'},{'SYN063-07'},{'SYN064-04'},{'SYN070-02'},{'SYN060-07'},{'SYN066-02'},{'SYN051-05'},{'SYN067-09'},{'SYN068-03'}];%{'SYN065-03'},{'SYN061-07'}];%,
%slow Flicker
% group.wt=[{'SYN069-04'},{'SYN049-06'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN047-05'},{'SYN050-05'},{'SYN058-07'},{'SYN059-07'},{'SYN062-05'},];%];%];%
% group.het=[{'SYN053-04'},{'SYN057-03'},{'SYN048-02'},{'SYN063-07'},{'SYN064-04'},{'SYN070-02'},{'SYN066-02'},{'SYN051-05'},{'SYN067-09'},{'SYN068-03'}];%,{'SYN060-07'}{'SYN065-03'},{'SYN061-07'}];%,

% group.htV=[{'SYN063-07'},{'SYN064-04'},{'SYN066-02'},{'SYN067-09'},{'SYN071-06'},{'SYN072-05'},{'SYN074-06'}];%;%];,{'SYN061-03'}
% group.htC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN067-13'},{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN061-10'}
% group.wtMale=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN069-03'}];%,{'SYN058-03'},{'SYN059-04'},

paired=0;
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
% 
% CGG=[{'wtFemES'},{'hetFemES'},{'wtMale'},{'hetMale'}];% 'wtvshet'   
CGG=[{'wt'},{'ht'}];% 'wtvshet'   

basedir=matDi(1).folder;
setnames=fn;
fs=2000;
for a=1:length(Areas) 
    for g=1:size(fn,1)% each group          
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k}(1:9);
            arCh=Areas{a}(1:3);
%             if all(arCh=='Vis')
%                 ChaStr='L2-3';
%                 ChaStr2='L1';
%                 ChaStr3='L4';
%             end
            if all(arCh=='HIP')
            ChaStr='Rad';
            ChaStr2='Pyr';
            cax=[0.15 0.4];
            end
            if  all(arCh=='PPC') || all(arCh=='AUD') 
                cax=[0.15 0.4]; 
                ChaStr='L5';
                ChaStr2='L4';
            end 
            if all(arCh=='Vis')
                ChaStr='L5';
                ChaStr2='L4';
                if freqAud==4
                   cax=[0.15 0.4]; 
                end
                if freqAud==2
                   cax=[0.15 0.5]; 
                end
            end
            
            if all(arCh=='Vis') && all(animal(1:6)=='SYN052')
               ChaStr ='L1';%'L2-3';
            end
            if all(arCh=='Vis') && all(animal(1:6)=='SYN048')
               ChaStr ='L2-3';%;
            end
            
            
            matD = dir(strcat(matDi(1).folder,'/',group.(fn{g}){1,k}(1:9),'/**/',group.(fn{g}){1,k},'*',nameprocesfile));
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
%             if all(animal(1:6)=='SYN049')
%                colCh =6;
%             end

            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            typeAUDSS=typeDATAperiod(end-3:end);
            alltypeAUD=typeAUDSS;
            rejnameVar=strcat('rejected_trials_',typeAUD,'Hz');
            trial2reject=Data.(rejnameVar);
            parfor h=1:length(DatArea{5,2}.(typeDATAperiod))
                  pera=[Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}'];                   
                if any(h==trial2reject)
                    continue
                end
%                 pera=[];
%                 chInfo=[];
%                 for cI=2:size(DatArea,2)
%                     pera=[pera;Data.(Areas{a}){St,cI}.(typeDATAperiod){1,h}'];                   
%                     chInfo{1,cI}=num2str(Data.(Areas{a}){2,cI});
%                 end
                TrialAll{1,h}=pera;
                TF = isfield(Data,timeRef);
                if TF==1
                    TimeAll{1,h}=(Data.(timeRef))./1000;   %(Data.timelineLF)./1000;     
                else
                    TimeAll{1,h}=(Data.(timeRef1))./1000; 
                end
            end
            clear Data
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
            cfg.foilim      = [0.5 50];      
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
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/',gender,'/',  fn{g}, animal,'_itpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},typeAUD,date,'.fig'],fig2);   
            ioFileSave([env.outputDir, ID, '/', typeAUD, '/',gender,'/', fn{g},animal,'_itpc_',Areas{a},'Ctx',DatArea{St,1}{1,1},typeAUD,date,'.png'],fig2);   

            clear F freq dataFT itc TimeAll TrialAll freaqW itcsub trial2reject colCh1 colCh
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
        saveas(figmeanitc,[env.outputDir,namef1,date,'.eps'],'epsc')
        clear  itcFT ersFraqW
    end

       % stats
       C={'c',[0 0.447 0.741],'m',[1 0.4 0.6],'r','g'};
    if paired==1
       for gg=1:length(CGG)        
        figMfWTH=figure;
        CHoseGRN=CGG{gg};
        IndexGr = find(contains(fn,CHoseGRN));
        IGA(gg)=IndexGr(1);
        for gm=IndexGr(1):IndexGr(end)
            eachGS=ones(length(ersFraqWAll{gm,1}),1);   
            mean2=mean(ersFraqWAll{gm,1});
            ste2=std(ersFraqWAll{gm,1})/sqrt(length(ersFraqWAll{gm,1}));
            bar(gm,mean2,'FaceColor',C{gm});hold on    
            errorbar(gm,mean2,ste2,'.k');hold on 
        end  
        for el=1:length(ersFraqWAll{IndexGr(1),1})
            animal=group.(fn{IndexGr(1)}){el}(1:6);            
            for tg=IndexGr(1):IndexGr(end)
                sss=find(contains(group.(fn{tg}),animal));
                if ~isempty(sss)
                   EachS(:,tg)=ersFraqWAll{tg,1}(sss,1);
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
        title(strcat(CHoseGRN, 'mean itc at', trueFreq))
        ax=gca;
        ax.YLabel.String = 'mean itc ';
        ax.XTick=IndexGr;
        ax.YLim=[0 0.9];
        ax.XTickLabel=[fn(IndexGr)];

        namef1=[ ID '/' typeAUD '/' gender '/' fn{IndexGr} CHoseGRN 'Mean bars - SS' typeAUD '-' Areas{a}];
        ioFileSave([env.outputDir,namef1,'.fig'],figMfWTH);    
        saveas(figMfWTH,[env.outputDir,namef1,date,'.png'],'png')
        saveas(figMfWTH,[env.outputDir,namef1,date,'.eps'],'epsc')  
       end
    end
        
       %Mean bars wt vs het
    figMf=figure;
    M1=[];
    for i=1:length(fn)
        M1=[M1;ersFraqWAll{i,1}];
        meanWTHET(i,:)=[mean(ersFraqWAll{i,1})];
        steWTHET(i,:)=[std(ersFraqWAll{i,1})/sqrt(length(ersFraqWAll{i,1}))];
        bar([i],meanWTHET(i),'FaceColor',C{i});hold on  
        plot([i*ones(length(ersFraqWAll{i,1}),1)],[ersFraqWAll{i,1}],'o','MarkerSize', 7,'Color','k', 'MarkerFaceColor', 'k'); hold on    
    end
    ylim([0 1])
    errorbar(meanWTHET,steWTHET,'.k');hold on 
    title(strcat('WT vs HET mean itc at', trueFreq))
    ax=gca;
    ax.YLabel.String = 'mean itc ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];

    namef1=[ ID '/' typeAUD '/' gender '/WTvsHET Mean bars - SS' typeAUD '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.fig'],figMf);    
    saveas(figMf,[env.outputDir,namef1,date,'.png'],'png')
    saveas(figMf,[env.outputDir,namef1,date,'.pdf'],'pdf')  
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
        [pAp,tblAp,statsAp] = anovan(Yap,{g1p,g2p},'model',2,'varnames',{'genotype','sex'});%{g1p,g2p},'model',2,'varnames',{'genotype','sex'});%(Yap,g1pa); 
        [comparisonp,meansp,hp,gnamesp] = multcompare(statsAp,'Dimension',[1 2]);
        [pApa,tblApa,statsApa] = anovan(Yap,g1pa); 
        [comparisonpa,meanspa,hpa,gnamespa] = multcompare(statsApa);

    end
    %stats for only two groups
%     [ha,pa,cia,statsa]=ttest(ersFraqWAll{2,1},ersFraqWAll{1,1}(1:3));
    [hb,pb,cib,statsb]=ttest2(ersFraqWAll{1,1},ersFraqWAll{2,1});
    [hbm,pbm,cibm,statsbm]=ttest2(ersFraqWAll{3,1},ersFraqWAll{4,1});

    [pMW,hMW,statsMW] = ranksum(ersFraqWAll{1,1},ersFraqWAll{2,1});
    
    % GROUPE1 - GORUPE2 -> Pour le teste t
    group1=1;
    group2=2;
    group3=3;
    group4=4;    
    group5=5;
    group6=6;    
    titlestr=[ ID '/' typeAUD '/' gender '/' Areas{a} ];
    dof=length(group.(fn{group1})) + length(group.(fn{group2}))-2; %degrees of freedom 
    [tscore,~] = pairedTtest(itcALL{group2,:,:},itcALL{group1,:,:},0,1);    
    log=0;
    PlotTtestTFS(tscore,times,freqs,dof,fn{group1},fn{group2},titlestr,env,xlimits,ylimits,log);%plot and save figures
        
    dof1=length(group.(fn{group1})) + length(group.(fn{group2}))-2; %degrees of freedom 
    [tscore1,~] = indepTtest(itcALL{group4,:,:},itcALL{group2,:,:},0,1);    
    PlotTtestTFS(tscore1,times,freqs,dof1,fn{group4},fn{group3},titlestr,env,xlimits,ylimits,log);%plot and save figures
%     
% %     dof2=length(group.(fn{group3})) + length(group.(fn{group4}))-1; %degrees of freedom 
% %     [tscore2,~] = pairedTtest(itcALL{group3,:,:},itcALL{group4,:,:},0,1);    
% %     PlotTtestTFS(tscore2,times,freqs,dof2,fn{group3},fn{group4},titlestr,env,xlimits,ylimits);%plot and save figures
% 
%     dof3=length(group.(fn{group1})) + length(group.(fn{group4}))-1; %degrees of freedom 
%     [tscore3,~] = indepTtest(itcALL{group1,:,:},itcALL{group4,:,:},0,1);    
%     PlotTtestTFS(tscore3,times,freqs,dof3,fn{group1},fn{group4},titlestr,env,xlimits,ylimits);%plot and save figures
%     
%     dof3=length(group.(fn{group4})) + length(group.(fn{group6}))-1; %degrees of freedom 
%     [tscore3,~] = indepTtest(itcALL{group4,:,:},itcALL{group6,:,:},0,1);    
%     PlotTtestTFS(tscore3,times,freqs,dof3,fn{group4},fn{group6},titlestr,env,xlimits,ylimits);%plot and save figures
%         
%     dof3=length(group.(fn{group4})) + length(group.(fn{group5}))-2; %degrees of freedom 
%     [tscore3,~] = indepTtest(itcALL{group4,:,:},itcALL{group5,:,:},0,1);    
%     PlotTtestTFS(tscore3,times,freqs,dof3,fn{group4},fn{group5},titlestr,env,xlimits,ylimits);%plot and save figures
% 
end