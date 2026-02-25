env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';%'SYN';
Areas={'AUD'};%,'PPC', 'Visual','HIP','PPC',
% %awake
%For 5Hz: {'SYN055-02'} {'SYN056-06'}{'SYN049-05'}
%For 10Hz:{'SYN055-05'}{'SYN056-01'} {'SYN049-01'}

% group.wtMale=[{'SYN052-02'},{'SYN054-02'},{'SYN056-06'},{'SYN046-03'},{'SYN049-05'}];%
% group.hetMale=[{'SYN064-01'},{'SYN055-02'},{'SYN057-01'},{'SYN048-06'},{'SYN063-03'}];
Nt='Choli_Veh';%'males';%CHANGE!%% Males 'FemalesHETE2'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% group.wtFemE=[{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'},{'SYN058-06'}];%
% group.hetFemE=[{'SYN051-02'},{'SYN061-03'},{'SYN066-05'},{'SYN067-10'},{'SYN068-03'},{'SYN070-12'}];%];%];%
group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-01'},{'SYN049-05'},{'SYN050-01'},{'SYN059-02'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'},{'SYN058-06'},{'SYN046-09'}];%
group.het=[{'SYN064-03'},{'SYN055-02'},{'SYN057-01'},{'SYN048-06'},{'SYN063-03'},{'SYN051-02'},{'SYN066-05'},{'SYN067-05'},{'SYN070-12'},{'SYN061-03'},{'SYN068-05'}];%

% group.het=[{'SYN063-03'},{'SYN064-06'},{'SYN066-05'},{'SYN065-08'},{'SYN071-01'},{'SYN072-01'},{'SYN074-01'}];%,      {'SYN067-05'};%];,{'SYN061-03'}
% group.hetC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN065-09'},{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,       ,{'SYN067-13'}{'SYN061-10'}
% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-04'},{'SYN050-01'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'}];%,{'SYN059-02'}

% group.hetV=[{'SYN071-01'},{'SYN072-01'},{'SYN074-01'}];%, {'SYN063-03'},{'SYN064-06'},{'SYN066-05'},{'SYN065-08'},     {'SYN067-05'};%];,{'SYN061-03'}
% group.hetC=[{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN065-09'},       ,{'SYN067-13'}{'SYN061-10'}
% group.wt=[{'SYN052-03'},{'SYN054-05'},{'SYN056-06'},{'SYN046-07'},{'SYN049-04'},{'SYN050-01'},{'SYN047-11'},{'SYN062-03'},{'SYN069-08'}];%,{'SYN059-02'}
% 

% group.WTtsc=[{'TSC014-01'},{'TSC001-01'},{'TSC005-01'},{'TSC004-01'},{'TSC009-01'}];%,,{'TSC008-01'}
% group.HETtsc=[{'TSC015-01'},{'TSC006-01'},{'TSC011-01'},{'TSC013-01'},{'TSC016-01'}];%,{'TSC018-01'},{'TSC007-01'},,{'TSC019-01'}
% group.KOtsc=[{'TSC010-01'},{'TSC002-01'},{'TSC003-01'}];

typeDATAperiod='DATAperiods5KHz';%% CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
Indexhz = strfind(typeDATAperiod,'Hz');
typeAUD=typeDATAperiod(12:Indexhz-1);
freqAud=str2double(typeDATAperiod(12));
timeRef='timeline';
nboots=500;
freqLow=[2:1:14];
freqHigh=[35:1:100];
T1=[0 0.6];
BLt=[-0.5 0];
meth='ozkurt';
CGG=[{'wt'},{'het'}];% 'wtvshet'   

fn=fieldnames(group);
fs=2000;

for g=1:size(fn,1)% each group          
    for k=1:length(group.(fn{g})) %each animal 
        animal=group.(fn{g}){1,k}(1:6);
        animalrec=group.(fn{g}){1,k}(1:9);
        if all(typeAUD(1:2)=='5K')
            nameprocesfile='_Process_PT.mat';% 
            typeDATAperiod=['DATAperiods5KHz'];
            typeAUDSS=typeDATAperiod(12:end);%'S1';;
            if all(animal=='SYN048')||all(animal=='SYN052')||all(animal=='SYN049')...
                    ||all(animal=='SYN057') ||all(animal=='SYN059') ||all(animal=='SYN058')%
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
        matD = dir(strcat(matDi(1).folder,'/',animalrec,'/**/',group.(fn{g}){1,k},'*',nameprocesfile));
        load(strcat(matD.folder,'/',matD.name));
        St=5;    %type of stimuli          
        DatArea=Data.(Areas{1});
        %reject artifacts
        rejnameVar=strcat('rejected_trials_',typeAUDSS);
        trial2reject=Data.(rejnameVar);
        for h=1:length(DatArea{5,2}.(typeDATAperiod))
            if any(h==trial2reject)
                continue
            end
            pera=[];
            base=[];
            for a=1:length(Areas) 
                arCh=Areas{a}(1:3);
                if all(arCh=='AUD')
                    ChaStr='L5';
                    ChaStr2='L4'; %if there is no channel 5 look for channel 4
                end
                if all(arCh=='Vis') || all(arCh=='PPC')
                    ChaStr='L5';
                    ChaStr2='L4';
                end
                if all(arCh=='HIP')
                    ChaStr='Rad';
                    ChaStr2='Pyr'; 
                end
                if all(arCh=='PPC')&& all(animal=='SYN053-04')
                    ChaStr='L5a';
                end

               DatArea2=Data.(Areas{a});
                %find channels
                cellfind = @(string)(@(cell_contents)(strcmp(string,cell_contents)));
                ChIsL=cellfun(cellfind(ChaStr),DatArea2);
                [rowCh,colCh]=find(double(ChIsL));
                if isempty(colCh)
                    ChIsL=cellfun(cellfind(ChaStr2),DatArea2);
                    [rowCh,colCh]=find(double(ChIsL));
                end
                if length(colCh)>1
                   colCh =colCh(end);
                end
                times=(Data.(timeRef))./1000;
                [Mt1,It1]=min(abs(times - (T1(1))));
                [Mt2,It2]=min(abs(times - (T1(2))));
                
                [Mtb1,Itb1]=min(abs(times - BLt(1)));
                [Mtb2,Itb2]=min(abs(times - BLt(2)));

                WchInfo{:,a}=strcat('Ch',num2str(DatArea2{2,colCh}),'-',DatArea2{1,colCh});
                pera=[pera;DatArea2{St,colCh}.(typeDATAperiod){1,h}(It1:It2,1)'];  
                base=[base;DatArea2{St,colCh}.(typeDATAperiod){1,h}(Itb1:Itb2,1)'];  
            end
            TrialAll{h,:}=pera;%
            BaseAll{h,:}=base;%
            TimeAll{1,h}=(Data.(timeRef)(1,It1:It2))./1000;   %(Data.timelineLF)./1000;                      
        end
        %organize data1
        IdxTrial=find(~cellfun(@isempty,TrialAll));
        dataMEGc=TrialAll(IdxTrial);   
        dataMEG=cell2mat(dataMEGc);
        dataBasec=BaseAll(IdxTrial);
        dataBase=cell2mat(dataBasec);
        
        cfg                     = [];
        cfg.Fs                  = 2000;
        cfg.phase_freqs         = freqLow;
        cfg.amp_freqs           = freqHigh;
        cfg.method              = meth;%('tort','ozkurt','plv','canolty) 
        cfg.filt_order          = 3;
        cfg.surr_method         = 'swap_blocks';
        cfg.surr_N              = nboots;
        cfg.amp_bandw_method    = 'centre_freq';%maxphase centre_freq number
%         cfg.amp_bandw           = 20;
        [MI_matrix_raw,MI_matrix_surr] = PACmeg(cfg,dataMEG);
        [MI_matrix_rawB,MI_matrix_surrB] = PACmeg(cfg,dataBase);
        meanSurr=squeeze(mean(MI_matrix_surr,1));
        StdSurro=squeeze(std(MI_matrix_surr));
        z_score=(MI_matrix_raw - meanSurr)./StdSurro;

        meanSurrB=squeeze(mean(MI_matrix_surrB,1));
        StdSurroB=squeeze(std(MI_matrix_surrB));
        z_scoreB=(MI_matrix_rawB - meanSurrB)./StdSurroB;
        
        itcA1.Stim(k,:,:)=squeeze(MI_matrix_raw);
        itcA1.Baseline(k,:,:)=squeeze(MI_matrix_rawB);
        itcASurro.Stim(k,:,:)=z_score; 
        itcASurro.Baseline(k,:,:)=z_scoreB;       
% %Figure area 1
%         fig2=figure; 
%         imagesc( freqsH, freqsL,squeeze(crossfreq.crsspctrm(a1,:,:)));%contour
%         axis xy
%         title(strcat(MethodUsed,animal,'-',Areas{a1},'Ctx'))
%         xlabel('amplitude Frequencies(Hz)')
%         ylabel('phase Frequencies(Hz)')
%         c=colorbar;
%         c.Label.String = [MethodUsed 'idx'];
% %             colormap(jet)
%         ioFileSave([env.outputDir, ID, '/', typeAUD, '/', MethodUsed fn{g}, animal,'_crossFreq_',Areas{a1},'Ctx',DatArea{St,1}{1,1},typeAUD,date,'.fig'],fig2);   
%         ioFileSave([env.outputDir, ID, '/', typeAUD, '/', MethodUsed fn{g},animal,'_crossFreq_',Areas{a1},'Ctx',DatArea{St,1}{1,1},typeAUD,date,'.png'],fig2);   
%      
%         clear F freq dataFT crossfreq TimeAll TrialAll Data WchInfo
    end
    itcALL{g,:}=itcA1;
    itcALLSurro{g,:}=itcASurro;
    close all
    clear itcA1
end
DataToSave.RawPAC=itcALL;
DataToSave.Surrogate=itcALLSurro;
DataToSave.Subjects=group;     
DataToSave.Parameters={'nboots', nboots; 'freqs1',freqLow; 'freqs2',freqHigh };

ioFileSave([env.outputDir, ID, '/', Nt, '/', meth, '/','PACresultsPACMEG', Areas{1},Areas{1},'.mat'], DataToSave);

[stat] = get_PAC_stats_Maria(itcALL{1,1}.Stim,itcALL{1,1}.Baseline,[freqLow(1),freqLow(end)],[freqHigh(1),freqHigh(end)],11);
statA=squeeze(stat.stat);

[statHet] = get_PAC_stats_Maria(itcALL{1,1}.Stim,itcALL{2,1}.Stim,[freqLow(1),freqLow(end)],[freqHigh(1),freqHigh(end)],11);
statHet=squeeze(stat.stat);

% GROUPE1 - GORUPE2 -> Pour le teste t
    group1=1;
    group2=2;
    group3=3;
    group4=4;    
    group5=5;
    group6=6;    
    for a=1:length(Areas)
        titlestr=[ ID '/' Nt '/'  Areas{a} ];
        dof=length(group.(fn{group1})) + length(group.(fn{group2})); %degrees of freedom 
        [tscore,~] = indepTtest(itcALL{group1,:}.(Areas{a}),itcALL{group2,:}.(Areas{a}),0,1);   
        for g1=1:size(fn,1)            
        meanitc=mean(itcALL{g1,1}.(Areas{a}),1);
        rmeanITC=squeeze(meanitc);
        figmeanitc=figure;
        imagesc(freqsH,freqsL,rmeanITC);
        set(gca,'XDir','normal','YDIR','normal');
        caxis([0.01 0.8])%c([0.0172 0.019])%color map limits 
        ylabel('High Frequencies (Hz)');
        xlabel('Low Frequencies (Hz)');
        title(['ITC mean - SS' typeAUD fn{g1} Areas{a} 'Ctx']);
        hold on;
        c=colorbar;
        c.Label.String = [MethodUsed 'idx'];
        colormap(jet); hold on
        namef1=[ ID '/' typeAUD '/' 'mean' fn{g1} MethodUsed typeAUD '-' Areas{a}];
        ioFileSave([env.outputDir,namef1,'.fig'],figmeanitc);    
        saveas(figmeanitc,[env.outputDir,namef1,date,'.png'],'png')
        saveas(figmeanitc,[env.outputDir,namef1,date,'.eps'],'epsc')

        end
    end
    PlotTtestTFS_PAC(tscore,freqsL,freqsH,dof,fn{group1},fn{group2},titlestr,env);%plot and save figures,freqLow,freqHigh


    
