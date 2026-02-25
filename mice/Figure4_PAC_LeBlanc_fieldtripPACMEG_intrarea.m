env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'all_Colinergic';
Areas={'Visual'};%,'PPC', 'Visual','HIP','PPC',

% group.wtMale=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'}];%
% group.hetMale=[{'SYN061-05'},{'SYN057-03'},{'SYN053-04'},{'SYN048-03'},{'SYN063-07'},{'SYN064-04'},{'SYN051-04'},{'SYN066-04'},{'SYN067-04'},{'SYN068-03'},{'SYN070-03'}];
group.htV=[{'SYN063-07'},{'SYN064-04'},{'SYN066-04'},{'SYN067-04'},{'SYN061-05'},{'SYN065-03'},{'SYN071-06'},{'SYN072-05'},{'SYN074-06'}];%;%];,{'SYN061-03'}
group.htC=[{'SYN063-08'},{'SYN064-09'},{'SYN066-12'},{'SYN067-13'},{'SYN061-12'},{'SYN065-09'},{'SYN071-07'},{'SYN072-07'},{'SYN074-07'}];%,{'SYN061-10'}
group.wtMale=[{'SYN062-08'},{'SYN052-02'},{'SYN054-04'},{'SYN056-02'},{'SYN046-06'},{'SYN049-04'},{'SYN047-12'},{'SYN050-05'},{'SYN058-03'},{'SYN059-04'},{'SYN069-03'}];%

nameprocesfile='Process_EXPdgStatic.mat';% 'Process_PreCHIRP_0100.mat'
typeDATAperiod='DATAperiods3Hz';%%  7_5 12_5 6 12 20 40 80 25 50 CHANGE IF NECESSARY DATAperiods6Hz  DATAperiods10Hz DATAperiods40Hz
Indexhz = strfind(typeDATAperiod,'Hz');
typeAUD=typeDATAperiod(12:end);
freqAud=str2double(typeDATAperiod(12));
timeRef='timeline';
nboots=500;
freqLow=[2:1:14];
freqHigh=[35:1:100];
T1=0;
T2=1.5;
BLt=[-0.5 0];
meth='ozkurt';
CGG=[{'wt'},{'het'}];% 'wtvshet'   

fn=fieldnames(group);
fs=2000;

for g=1:size(fn,1)% each group          
    for k=1:length(group.(fn{g})) %each animal 
        animal=group.(fn{g}){1,k}(1:6);
        animalrec=group.(fn{g}){1,k}(1:9);
        matD = dir(strcat(matDi(1).folder,'/',animalrec,'/**/',group.(fn{g}){1,k},'*',nameprocesfile));
        load(strcat(matD.folder,'/',matD.name));
        St=5;    %type of stimuli          
        DatArea=Data.(Areas{1});
        %reject artifacts
        rejnameVar=strcat('rejected_trials_',typeAUD);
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
                    ChaStr='L4';
                    ChaStr2='L5';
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
                [Mt1,It1]=min(abs(times - (T1)));
                [Mt2,It2]=min(abs(times - (T2)));
                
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
%         cfg.amp_bandw           = 15;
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
    clear itcA1 itcASurro
end
DataToSave.RawPAC=itcALL;
DataToSave.Surrogate=itcALLSurro;
     
DataToSave.Parameters={'nboots', nboots; 'freqs1',freqLow; 'freqs2',freqHigh };

ioFileSave([env.outputDir, ID, '/', typeAUD, '/', meth, '/','PACresultsPACMEG', Areas{1},Areas{1},'.mat'], DataToSave);

