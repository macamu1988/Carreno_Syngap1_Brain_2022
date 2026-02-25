env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\SYN\SYN*'); % ****  DATA DIRECTORY  ****
Areas={'AUD'};%,'Visual','PPC'
typeDATAperiod='DATAperiodsUP';%% CHANGE IF NECESSARY DATAperiodsDown DATAperiodsUP
% typeDATAperiod2='DATAperiodsRANUP';%% CHANGE IF NECESSARY DATAperiods10Kh DATAperiods
ID='SYN';
typeAUD=typeDATAperiod(12:end);
if all(typeAUD=='UP') 
    typeAUD='UP';
end
%females 200
% group.wtFemES=[{'SYN047-11'},{'SYN059-08'}];%,,{'SYN047-12'}
% group.wtFemDI=[{'SYN050-02'},{'SYN047-03'}];%,{'SYN047-05'}
% 
% group.hetFemES=[{'SYN051-02'}];%
% group.hetFemDI=[{'SYN051-01'}];%

%females 100
% group.wtFemES=[{'SYN050-04'},{'SYN047-04'}];%
% group.wtFemDI=[{'SYN050-05'},{'SYN047-03'}];%,{'SYN047-05'}
% 
% group.hetFemES=[{'SYN051-05'}];%
% group.hetFemDI=[];%{'SYN051-01'}

% 0-200
% group.wtMale=[{'SYN056-02'},{'SYN052-03'},{'SYN054-05'},{'SYN049-04'},{'SYN046-08'}];%
% group.wtMaleE=[{'SYN056-05'},{'SYN052-05'},{'SYN054-07'}];%,{'SYN046-07'}
% group.wtMaleK=[{'SYN052-06'}];%
% group.hetMale=[{'SYN048-03'},{'SYN057-03'},{'SYN055-04'}];%{'SYN053-05'},
% group.hetMaleE=[{'SYN048-06'},{'SYN057-06'},{'SYN055-06'}];%,{'SYN053-07'}
% group.hetMaleK=[{'SYN048-07'}];

% 0-100
group.wtMale=[{'SYN054-03'},{'SYN050-05'},{'SYN052-02'},{'SYN056-06'},{'SYN046-09'},{'SYN049-04'}];%
group.hetMale=[{'SYN063-08'},{'SYN048-05'},{'SYN057-02'},{'SYN055-03'}];%,{'SYN064-06'}{'SYN065-06'},
% 
group.wtFem=[{'SYN047-04'},{'SYN062-06'},{'SYN069-08'},{'SYN068-08'},{'SYN050-05'}];%{'SYN050-05'},
group.hetFem=[{'SYN051-04'},{'SYN066-05'},{'SYN067-08'},{'SYN061-06'}];%

% group.wt=[{'SYN054-08'},{'SYN052-03'},{'SYN056-06'},{'SYN049-04'},{'SYN046-09'},{'SYN050-05'},{'SYN047-04'},{'SYN062-06'},{'SYN069-08'}];%
% group.het=[{'SYN064-06'},{'SYN065-06'},{'SYN048-05'},{'SYN057-02'},{'SYN055-03'},{'SYN051-04'},{'SYN066-05'},{'SYN067-08'},{'SYN061-06'}];%,{'SYN069-07'}

toi=-0.2:0.005:2.5;
foi=3:0.5:200;
wid=10;
xlimits=[-0.1 2];%[-0.1 1];[0.9 2.2]
ylimits=[3 100];
cax=[0.15 0.35];
fn=fieldnames(group);
basedir=matDi(1).folder;
setnames=fn;
fs=2000;
ChaStr='L5';

for a=1:length(Areas) 
    for g=1:size(fn,1)% each group          
        for k=1:length(group.(fn{g})) %each animal 
            animal=group.(fn{g}){k}(1:9);

            nameprocesfile='Process_CHIRP_0100.mat';%100 200
            NameChirpType=nameprocesfile(end-7:end-4);
            matD = dir(strcat(matDi(1).folder,'/',group.(fn{g}){1,k}(1:9),'/**/',group.(fn{g}){1,k},'*',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            St=4;    %type of stimuli      
            if all(animal(1:6)=='SYN046') || all(animal(1:6)=='SYN047') 
                St=5;    %type of stimuli 
            end
            DatArea=Data.(Areas{a});
            cellfind = @(string)(@(cell_contents)(strcmp(string,cell_contents)));
            ChIsL=cellfun(cellfind(ChaStr),DatArea);
            [rowCh,colCh]=find(double(ChIsL));
            chInfo={strcat('Ch',num2str(DatArea{2,colCh}),'-',DatArea{1,colCh})};
            rejnameVar=strcat('rejected_trials_',typeAUD);
            trial2reject=Data.(rejnameVar);
            pera=[];
            for h=1:length(DatArea{St,2}.(typeDATAperiod))
                if ~all(animal=='SYN052-02') && ~all(animal=='SYN049-04') && any(h==trial2reject)
                    continue
                end
                pera=Data.(Areas{a}){St,colCh}.(typeDATAperiod){1,h}';                         
                TrialAll{1,h}=pera;
                TimeAll{1,h}=(Data.timeline)./1000;   %(Data.timelineLF)./1000;                   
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
            cfg.foi      = foi;      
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
            fig2=figure;
 
            imagesc(times, freqs,itcsub); 
            axis xy
            xlim(xlimits) ;
            ylim(ylimits) ;    
            caxis(cax)
            title(strcat('inter-trial phase coherence',animal,'-',Areas{a},'Ctx-Chirp',typeAUD))
            line([0;0],[0;300],[0,0],'linestyle','--','color','r', 'linewidth',2);
            xlabel('Time')
            ylabel('Frequency(Hz)')
            c=colorbar;
            c.Label.String = 'Coherence idx';
            colormap(jet)
            ioFileSave([env.outputDir, ID, '/',NameChirpType, '/',typeAUD, '/', ID fn{g},animal,'_itpc_','-',Areas{a},'Ctx-Chirp','.fig'],fig2);   
            ioFileSave([env.outputDir, ID, '/',NameChirpType,'/', typeAUD, '/', ID fn{g},animal,'_itpc_','-',Areas{a},'Ctx-Chirp','.png'],fig2);   
            ioFileSave([env.outputDir, ID, '/',NameChirpType,'/', typeAUD, '/', ID fn{g},animal,'_itpc_','-',Areas{a},'Ctx-Chirp','.eps'],fig2,[],'epsc');   

            clear F freq dataFT itc itcsub
%             close 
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
        title(['ITC mean - CHIRP' NameChirpType typeAUD fn{g} Areas{a} 'Ctx']);
        hold on;
        line([0;0],[0;300],[5,5],'linestyle','--','color','r');
        c=colorbar;
        c.Label.String = 'Coherence idx';
        colormap(jet)
        namef1=[ ID '/' NameChirpType '/' typeAUD '/' ID fn{g} fn{g} 'ITC mean - CHIRP-' Areas{a} 'Ctx_Chirp' nameprocesfile(end-7:end-4)];
        ioFileSave([env.outputDir,namef1,'.fig'],figmeanitc);    
        saveas(figmeanitc,[env.outputDir,namef1,'.png'],'png')
        saveas(figmeanitc,[env.outputDir,namef1,'.eps'],'epsc')
        clear  itcFT meanitc
    end

       % stats
    % GROUPE1 - GORUPE2 -> Pour le teste t
    group1f=1;
    group1m=2;
    group2f=3;
    group2m=4;    

    titlestr=[ ID '/' NameChirpType '/' typeAUD '/' ID fn{g} 'CHIRP- ' Areas{a} 'Ctx-Ttest'];
    dof=length(group.(fn{group1f})) + length(group.(fn{group1m}))-1; %degrees of freedom 
    [tscore,~] = indepTtest(itcALL{group1m,:,:},itcALL{group1f,:,:},0,1);    
    PlotTtestTFS(tscore,times,freqs,dof,fn{group1m},fn{group1f},titlestr,env,xlimits,ylimits,0);%plot and save figures
    
    dof1=length(group.(fn{group1f})) + length(group.(fn{group2f}))-1; %degrees of freedom 
    [tscore1,~] = indepTtest(itcALL{group2f,:,:},itcALL{group1f,:,:},0,1);    
    PlotTtestTFS(tscore1,times,freqs,dof1,fn{group2f},fn{group1f},titlestr,env,xlimits,ylimits,0);%plot and save figures
    
    dof2=length(group.(fn{group2f})) + length(group.(fn{group2m}))-1; %degrees of freedom 
    [tscore2,~] = indepTtest(itcALL{group2m,:,:},itcALL{group2f,:,:},0,1);    
    PlotTtestTFS(tscore2,times,freqs,dof2,fn{group2m},fn{group2f},titlestr,env,xlimits,ylimits,0);%plot and save figures
    
    dof3=length(group.(fn{group1m})) + length(group.(fn{group2m}))-1; %degrees of freedom 
    [tscore3,~] = indepTtest(itcALL{group2m,:,:},itcALL{group1m,:,:},0,1);    
    PlotTtestTFS(tscore3,times,freqs,dof3,fn{group2m},fn{group1m},titlestr,env,xlimits,ylimits,0);%plot and save figures

end