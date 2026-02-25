% it calculates the psd during AUDITORY Evoked respones (5 and 10 KHz) in each brain area
env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('H:\GDC\TOCOPY\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
ID= 'SYN';
Areas={'AUD','Visual','PPC'};%'AUD','HIP'
tpv=1;%alpha value for stats ,1=0.03; 2=0.01

%awake
% group.wtFemES=[{'SYN047-11'},{'SYN050-06'},{'SYN058-02'},{'SYN059-06'},{'SYN062-05'},{'SYN069-03'}];%];%];%
% % % group.wtFemDI=[{'SYN047-07'},{'SYN050-02'},{'SYN058-08'},{'SYN059-05'},{'SYN062-04'},{'SYN069-05'}];%];%
% % % group.wtFemDiE=[];%{'SYN047-10'},{'SYN050-08'},{'SYN058-09'},{'SYN059-10'}];%
% % % group.wtFemDiK=[];%{'SYN050-10'},{'SYN058-11'},{'SYN059-13'}];%
% % 
% group.hetFemES=[{'SYN051-05'},{'SYN061-02'},{'SYN066-02'},{'SYN067-01'},{'SYN068-03'},{'SYN070-01'}];%];%];%{'SYN051-04'}
% % % group.hetFemDI=[{'SYN051-06'},{'SYN061-04'},{'SYN066-06'},{'SYN067-04'},{'SYN068-04'},{'SYN070-12'}];%
% % % group.hetFemDIE=[];%{'SYN051-08'}];%
% % % group.hetFemK=[];%{'SYN051-10'}];%
% 
% group.wtMale=[{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];%
% % group.wtMaleE=[{'SYN054-07-02'},{'SYN056-05-02'},{'SYN052-05-02'},{'SYN049-06-01'}];%
% % group.wtMaleK=[{'SYN054-09-02'},{'SYN056-07-02'},{'SYN052-06-02'}];%
% group.hetMale=[{'SYN064-02'},{'SYN048-01'},{'SYN057-02'},{'SYN055-02'},{'SYN053-07'}];%;%];,{'SYN065-01'},{'SYN063-01'}
% % group.hetMaleE=[{'SYN048-06-01'},{'SYN055-06-02'},{'SYN057-06-02'}];
% % group.hetMaleK=[{'SYN048-07-01'},{'SYN055-08-02'},{'SYN057-08-02'},];

group.wt=[{'SYN047-11'},{'SYN050-06'},{'SYN058-02'},{'SYN059-03'},{'SYN062-02'},{'SYN069-02'},{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];
group.het=[{'SYN051-05'},{'SYN061-02'},{'SYN066-06'},{'SYN067-01'},{'SYN068-03'},{'SYN070-01'},{'SYN064-02'},{'SYN048-01'},{'SYN057-07'},{'SYN055-02'},{'SYN053-08'}];
Nt='all';%CHANGE!%%'FemalesHETE2'%%%%%%%%%%%%66-06%%%%%%%%59-02%%%%%%%%68-03%%%%62-05%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fn=fieldnames(group);
% PSD parameters
Fs = 2000;   
Period = 2;
Pad =0.5;
TotalLenght=60;
ChaStr='L5';
ChaStr2='L4'; %if there is no channel 5 look for channel 4
for g=1:size(fn,1)% each group
    for k=1:length(group.(fn{g})) %each animal 
        animal=group.(fn{g}){k}(1:9);        
        filename=group.(fn{g}){k};
        nameprocesfile='Process_SteadyState.mat';% 'Process_PreCHIRP_0100.mat'
        matD = dir(strcat(matDi(1).folder,'/',group.(fn{g}){1,k}(1:end),'/**/',group.(fn{g}){1,k}(1:end),'*',nameprocesfile));
        load(strcat(matD.folder,'/',matD.name));
        
            for a=1:length(Areas)
                arCh=Areas{a}(1:3);
                if all(arCh=='HIP')
                    ChaStr='Rad';
                    ChaStr2='Pyr';
                end
                if all(arCh=='Vis')
                    ChaStr='L4';
                    ChaStr2='L5'; %if there is no channel 5 look for channel 4
                end
                %organize data for fieldtriptoolbox
                St=4;
                permArFreq=[];
                permArSpect=[];            
                AreasData=fieldnames(Data);
                AAreas= strfind(AreasData, Areas{a});
                indexArea=find(~cellfun(@isempty,AAreas));
                if isempty (indexArea)
                    continue
                end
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
                PeriodSample=Period*Fs;
                TotalLenghtSampl= TotalLenght*Fs;               
                secondE=Data.Tags.AUD3(1);
                firstE=secondE-TotalLenght;%10                    
                [vale1,IdxE1]=min(abs(Data.Time-firstE));
                [vale2,IdxE2]=min(abs(Data.Time-secondE));
                totapera=Data.(Areas{a}){St,colCh(1)}(IdxE1:IdxE2);
                tRest=1:PeriodSample:TotalLenghtSampl;%  
                for t=1:length(tRest)-1
                    pera{a,t}= DatArea{4,colCh}(tRest(t):tRest(t+1)); 
                end
            end
            time=linspace(0,Period*1000,length(pera{1,t}));
            EEG{k,g}.data=pera;
            EEG{k,g}.time=time;
            EEG{k,g}.fs=Fs;
            EEG{k,g}.channels=Areas;
            EEG{k,g}.groupID=fn{g}; 
            EEG{k,g}.AnimalName=filename;
            clear pera
    end
end

Strfilename=strcat(env.outputDir,filesep,'Process_RestingState_Segmented.mat');
save(Strfilename,'EEG');

