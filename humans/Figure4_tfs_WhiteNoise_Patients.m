% it calculates the psd during AUDITORY Evoked respones (5 and 10 KHz) in each brain area
env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\Syngap_Val*'); % ****  DATA DIRECTORY  ****
pathWN=('D:\MABEL\GDC\DATA\Syngap_Val\');
load([pathWN,'ffts_WN_CO_SYN.mat']);

Nt='AllSexes';%CHANGE!%% Males 'FemalesHETE2'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tpv=1;
log=0;%0 for linear and 1 for log scale
group.Ctrl=fftdata{1,1};%
group.Syng=fftdata{1,2};
ID='SYN';
fn=fieldnames(group);
% PSD parameters
Areas = {'F_frontal', 'Cz', 'F_Occipital', 'L_Temporal', 'R_Temporal'};
typeAUD='WN';
%% design filter (
fs=1000;%frequency sampling fs for lfp and 20000 for .dat

xlimits=[-100 800];
ylimits=[6 100];
T1=[300,530];
WantFreq1=[4 12];
trueFreq1=num2str(WantFreq1);
WantFreq2=[35 100];
trueFreq2=num2str(WantFreq2);
WantFreq3=[14 28];
trueFreq3=num2str(WantFreq3);
cax=[-0.8 0.8];

%params for tfs
winsize=350;
bl=[-500 0];
cycles=[2 0.5];
timesout=400;
if log==1
    logT='log';
elseif log==0
    logT='linear';
end

for a=2%:length(Areas) 
    for g=1:size(fftdata,2)% each group   
        allsubjects=group.(fn{g}).subjects;
        for k=1:length(allsubjects) %each subject 
            Sj=allsubjects{k};
%             if all(Sj=='C051') || all(Sj=='C052') %|| all(Sj=='C044')
%                continue 
%             end
            allData=squeeze(group.(fn{g}).rawdata{1,k}(a,:,:));
            timeAll=group.(fn{g}).times;%time raw data
            % Compute a time-frequency decomposition for every electrode
            figTFS=figure;% ('visible','off')
            tit=strcat('TFS - ', fn{g},Sj,Areas{a},'Ctx',typeAUD);
            
            [ers,itcC,powbase,tim1,freq1,erspboot,itcboot,tfdata] = newtimef(allData, size(allData,1), [timeAll(1) timeAll(end)], fs, cycles,...  % cycles=[2 0.5]
                'winsize',winsize,'plotitc','on','nfreqs',100,'timesout',timesout,'baseline', bl,'plotphasesign','off','maxfreq',100,'plotersp','on',...
                'alpha' , 0.05,'freqscale',logT,'pcontour','on','title', tit);%
            [Mt1,It1]=min(abs(tim1 - (T1(1))));
            [Mt2,It2]=min(abs(tim1 - (T1(2))));
            [Mf1,If1]=min(abs(freq1 - (WantFreq1(1))));
            [Mf2,If2]=min(abs(freq1 - (WantFreq1(2))));
            [Mf1a,If1a]=min(abs(freq1 - (WantFreq2(1))));
            [Mf2a,If2a]=min(abs(freq1 - (WantFreq2(2))));
            [Mf1b,If1b]=min(abs(freq1 - (WantFreq3(1))));
            [Mf2b,If2b]=min(abs(freq1 - (WantFreq3(2))));
            freaqW=nanmean(ers(If1:If2,It1:It2));
            freaqWa=nanmean(ers(If1a:If2a,It1:It2));
            freaqWb=nanmean(ers(If1b:If2b,It1:It2));
            ersFraqW(k,:)=nanmean(freaqW);
            ersFraqWa(k,:)=nanmean(freaqWa);
            ersFraqWb(k,:)=nanmean(freaqWb);
            GammaOverTime(k,:)=freaqW;
            TimePlotGOT=tim1(It1:It2);
            freqs(k,:)=freq1;
            times(k,:)=tim1;
            ersp(k,:,:)=ers;
            ioFileSave([env.outputDir, fn{g}, Sj,'_TFSitpc_',Areas{a},'Ctx','.fig'],figTFS);   
            ioFileSave([env.outputDir, fn{g},Sj,'_TFSitpc_',Areas{a},'Ctx','.png'],figTFS);   
            close
        end        
        erspAll{g,:,:}=ersp;   
        ersFraqWAll{g,:}=ersFraqW;
        ersFraqWAll2{g,:}=ersFraqWa;
        ersFraqWAll3{g,:}=ersFraqWb;
        ersGOTAll{g,:}=GammaOverTime;
        meanersp=mean(ersp,1);
        rmean=reshape(meanersp, [length(freqs), length(times)]);
        figmean=figure;
        imagesc(times(1,:),freqs(1,:),rmean);
        if log==1
            set(gca,'XDir','normal','YDIR','normal','YScale', 'log','YTick',(0:10:100));%);%,
        elseif log==0
            set(gca,'XDir','normal','YDIR','normal');%);%,
        end
        xlim(xlimits)
%         ylim(ylimits)
        ylabel('Frequences (Hz)');
        xlabel('Time (ms)');
        title(['TFS mean - PT' fn{g} Areas{a} 'Ctx']);
        hold on;
        colorbar;
        colormap(jet);
        caxis(cax)
        line([0;0],[0;100],[5,5],'linestyle','--','color','r');
        namef1=[fn{g} 'TFS-ITC mean - PT-' Areas{a}];
        ioFileSave([env.outputDir,namef1,'.fig'],figmean);    
        saveas(figmean,[env.outputDir,namef1,'.png'],'png')
        saveas(figmean,[env.outputDir,namef1,'.eps'],'eps')

        clear ersp GammaOverTime ersFraqW ersp ersFraqWb ersFraqWa
    end  
    C={'b','r',[0 0.447 0.741],'m',[1 0.4 0.6],'g'};
    %band1 
    figMf=figure;
    for gm=1:length(ersFraqWAll)
        eachGS=ones(length(ersFraqWAll{gm,1}),1);   
        mean2=mean(ersFraqWAll{gm,1});
        ste2=std(ersFraqWAll{gm,1})/sqrt(length(ersFraqWAll{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq1))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%
    namef1=[ ID '/' typeAUD '/' 'Mean bars ' trueFreq1 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf);    
    saveas(figMf,[env.outputDir,namef1,'.pdf'],'pdf')  
    %band 2
    figMf2=figure;
    for gm=1:length(ersFraqWAll2)
        eachGS=ones(length(ersFraqWAll2{gm,1}),1);   
        mean2=mean(ersFraqWAll2{gm,1});
        ste2=std(ersFraqWAll2{gm,1})/sqrt(length(ersFraqWAll2{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll2{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll2{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq2))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=['Mean bars' trueFreq2 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf2);    
    saveas(figMf2,[env.outputDir,namef1,'.pdf'],'pdf')  
    [h,p,ci,stats] = ttest2(ersFraqWAll2{1,1},ersFraqWAll2{2,1});
    %band 3
    figMf3=figure;
    for gm=1:length(ersFraqWAll3)
        eachGS=ones(length(ersFraqWAll3{gm,1}),1);   
        mean2=mean(ersFraqWAll3{gm,1});
        ste2=std(ersFraqWAll3{gm,1})/sqrt(length(ersFraqWAll3{gm,1}));
        bar(gm,mean2,'FaceColor',C{gm});hold on    
        errorbar(gm,mean2,ste2,'.k');hold on 
        for l=1:size(ersFraqWAll3{gm,1},2)
            scatter(gm*eachGS,ersFraqWAll3{gm,1},'ok', 'filled');hold on      
        end
    end
    title(strcat('mean power at', trueFreq3))
    ax=gca;
    ax.YLabel.String = 'mean power ';
    ax.XTick=[1:length(fn)];
    ax.XTickLabel=[fn];%{'estrus'},{'diestrus'},{'di+Estradiol'}
    namef1=['Mean bars' trueFreq3 '-' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.png'],figMf3);    
    saveas(figMf3,[env.outputDir,namef1,'.pdf'],'pdf')  
%gamma over time    
    figGOT=figure;
    for gm=1:length(ersGOTAll)
        mean2=mean(ersGOTAll{gm,1});
        ste2=std(ersGOTAll{gm,1})/sqrt(length(ersGOTAll{gm,1}));
        h1(2*gm-1)=plot(TimePlotGOT, mean2,'color',C{gm},'LineWidth',2); hold on
        plot(TimePlotGOT, mean2+ste2,':','color',C{gm}); hold on
        plot(TimePlotGOT, mean2-ste2,':','color',C{gm}); hold on
        title(strcat('Mean Gamma Over Time',Areas{a})); hold on            
        xlabel('Time(ms)'); hold on
        ylabel('Power(dB)'); hold on           
    end 
    groupe1=[ersGOTAll{1,1}(:,:)];%
    groupe2=[ersGOTAll{2,1}(:,:)];%
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);  
    dof=size(groupe1,1) + size(groupe2,1)-2;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%
    IdxSt=find (tpvalue);
    vals = zeros(length(TimePlotGOT),1);
    vals(IdxSt) =max(ylim);
    h=bar(TimePlotGOT,abs(vals)','FaceColor','r','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;
    xlim([-10 800])
    legend([h1(1),h1(3),h(1)],fn{1},fn{2},'ctrl-syngap')
    namef1=['MeanGammaOverTime' Areas{a}];
    ioFileSave([env.outputDir,namef1,'.fig'],figGOT);    
    saveas(figGOT,[env.outputDir,namef1,date,'.png'],'png')
    saveas(figGOT,[env.outputDir,namef1,date,'.eps'],'epsc')  
    

    % stats
    % GROUPE1 - GORUPE2 -> Pour le teste t
    group1=1;
    group2=2;

    titlestr=['Aud'  Areas{a} 'Ctx-Ttest'];
    dof=length(group.(fn{1}).subjects) + length(group.(fn{2}).subjects)-2; %degrees of freedom 
    [tscore,~] = indepTtest(erspAll{group2,:,:},erspAll{group1,:,:},0,1);    
    PlotTtestTFS(tscore,times(1,:),freqs(1,:),dof,fn{group1},fn{group2},titlestr,env,xlimits,ylimits,log);%plot and save figures
        
    DataToSave.tfs=erspAll;
    DataToSave.TimeLine=times(1,:);
    DataToSave.Frequencies=freqs(1,:);
    DataToSave.Parameters={'winsize', winsize; 'timesout',timesout; 'baseline',bl; 'cycles',cycles;'groupsID',fn };
    ioFileSave([env.outputDir, 'TFSresults', Areas{a},Areas{a},'.mat'], DataToSave);


end
