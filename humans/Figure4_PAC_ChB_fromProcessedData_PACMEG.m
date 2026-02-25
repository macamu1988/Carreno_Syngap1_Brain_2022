env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\ANALYSIS\ball_tasks\analysishumans\output\PAC_ChB_fieldtripPACMEG_intrarea\ozkurt\PAC*'); % ****  DATA DIRECTORY  ****
for a=2%1:length(matDi)
    filetoload=matDi(a).name;
    load([matDi(1).folder,filesep,filetoload])
    Areas={filetoload(17:end-4)};%
    freqLow=values.Parameters{2,2};
    freqHigh=values.Parameters{3,2};
    xlima=[2 14];

    DataStimWT=values.RawPAC{1,1}.Stim;
    DataStimHET=values.RawPAC{2,1}.Stim;
    DataBaselineWT=values.RawPAC{1,1}.Baseline;
    DataBaselineHET=values.RawPAC{2,1}.Baseline;

    DataStimWTs=values.Zscore{1,1}.Stim;
    DataStimHETs=values.Zscore{2,1}.Stim;
    DataBaselineWTs=values.Zscore{1,1}.Baseline;
    DataBaselineHETs=values.Zscore{2,1}.Baseline;

    [statWT] = get_PAC_stats_Maria(DataStimWTs,DataBaselineWTs,[freqLow(1),freqLow(end)],[freqHigh(1),freqHigh(end)],size(DataStimWT,1),size(DataStimWT,1));
    fig1=make_smoothed_comodulograms(statWT, [freqLow],[freqHigh]);
    namef1=['Stat_WTbaselinevsWTStimulation_CHBD' Areas{1}];
    xlim([xlima])
    ioFileSave([env.outputDir,Areas{1},filesep,namef1,'.png'],fig1);    
    saveas(fig1,[env.outputDir,Areas{1},filesep,namef1,'.pdf'],'pdf')

    [statHet] = get_PAC_stats_Maria(DataStimHETs,DataBaselineHETs,[freqLow(1),freqLow(end)],[freqHigh(1),freqHigh(end)],size(DataStimHET,1),size(DataStimHET,1));
    fig1=make_smoothed_comodulograms(statHet, [freqLow],[freqHigh]);
    namef1=['Stat_HETbaselinevsHETStimulation_CHBD' Areas{1}];
    xlim([xlima])
    ioFileSave([env.outputDir,Areas{1},filesep,namef1,'.png'],fig1);    
    saveas(fig1,[env.outputDir,Areas{1},filesep,namef1,'.pdf'],'pdf')


    [statWTHet] = get_PAC_stats_Independent_Maria(DataStimHETs,DataStimWTs,[freqLow(1),freqLow(end)],[freqHigh(1),freqHigh(end)],size(DataStimHET,1),size(DataStimWT,1));
    fig2=make_smoothed_comodulograms(statWTHet, [freqLow],[freqHigh]);
    namef1=['Stat_HETstimvsWTstim_CHBD',Areas{1}];
    xlim([xlima])
    caxis([-2 2])
    ioFileSave([env.outputDir,Areas{1},filesep,namef1,'.png'],fig2);    
    saveas(fig2,[env.outputDir,Areas{1},filesep,namef1,'.pdf'],'pdf')

    ALLD=[{DataBaselineWTs};{DataStimWTs};{DataBaselineHETs};{DataStimHETs}];
    fn=[{'BaselineWT'};{'StimWT'};{'BaselineHET'};{'StimHET'}];
    statsAll=[{statWT};{statWT};{statHet};{statHet}];

    for g1=1:size(ALLD,1)            
    meanitc=mean(ALLD{g1,1},1);
    rmeanITC=squeeze(meanitc);
    figmeanitc=make_smoothed_comodulogramsZscore(rmeanITC, freqLow, freqHigh);
    title([fn{g1} Areas{1}])
    caxis([-0.03 0.03])%c([0.0172 0.019])%color map limits 
    xlim(xlima)
    namef1=[ fn{g1} 'meanPACzscore' Areas{1}];
    ioFileSave([env.outputDir,namef1,'.fig'],figmeanitc);    
    saveas(figmeanitc,[env.outputDir,Areas{1},filesep,namef1,'.png'],'png')
    saveas(figmeanitc,[env.outputDir,Areas{1},filesep,namef1,'.eps'],'epsc')

    end
    titlestr=[Areas{1} filesep 'ttest' Areas{1}];
    dof=size(DataStimHET,1)+size(DataStimWT,1)-2; %degrees of freedom 
    [tscore,~] = indepTtest(DataStimWTs,DataStimHETs,0,1);   
    PlotTtestTFS_PAC(tscore,freqHigh,freqLow,dof,fn{1},fn{2},titlestr,env);%plot and save figures,freqLow,freqHigh

    %Bars means values %Figure all repeated measures
    givenfreqs=[{[7 7]}, {[38 48]}];
    for g1=1:size(ALLD,1)   
        values1=getsignificantvaluesPAC(statsAll{g1},ALLD{g1,1},givenfreqs);
        meanT(g1,:)=mean(values1);
        steT(g1,:)=std(values1)/sqrt(length(values1));           
        allvals{g1,:}=values1;
    end
    fga=figure;
    bar([1:length(meanT)],meanT);hold on    
    errorbar([1:length(meanT)], meanT,steT,'ok');hold on     
    for g1=1:size(ALLD,1)  
        scatter(g1*ones(size(allvals{g1,:},2),1),allvals{g1,:},'k','filled');hold on      
    end     
    xticklabels(fn)
    ylabel('MI:z-score');
    title([Areas{1}]);
    namef1=[ 'PACval mean bars Baseline-Stim' Areas{1} 'Ctx'];
    ioFileSave([env.outputDir,Areas{1},filesep,namef1,'.png'],fga);    
    saveas(fga,[env.outputDir,Areas{1},filesep,namef1,'.pdf'],'pdf')

    %Figure WT vs het
    ALLDg=[{DataStimWTs};{DataStimHETs}];
    fng=[{'StimWT'};{'StimHET'}];
    statsAllg=[{statWTHet};{statWTHet}];
    for g1=1:size(ALLDg,1)   
        values1g=getsignificantvaluesPAC(statsAllg{g1},ALLDg{g1,1},givenfreqs);
        meanTg(g1,:)=mean(values1g);
        steTg(g1,:)=std(values1g)/sqrt(length(values1g)); 
        if g1==1
           [h,j]=max(values1g); 
           values1g(j)=[];
           [h,j]=max(values1g); 
           values1g(j)=[];
           [h,j]=max(values1g); 
           values1g(j)=[];
        end
        if g1==2
           [h,j]=min(values1g); 
           values1g(j)=[];
        end
        allvalsg{g1,:}=values1g;
    end
    %Figure all repeated measures
    fga1=figure;
    bar([1:length(meanTg)],meanTg);hold on    
    errorbar([1:length(meanTg)], meanTg,steTg,'ok');hold on     
    for g1=1:size(ALLDg,1)  
        scatter(g1*ones(size(allvalsg{g1,:},2),1),allvalsg{g1,:},'k','filled');hold on      
    end     
    xticklabels(fng)
    ylabel('MI:z-score');
    title([Areas{1}]);
    namef1=[ 'PACval mean bars' Areas{1} 'Ctx'];
    ioFileSave([env.outputDir,Areas{1},filesep,namef1,'.png'],fga1);    
    saveas(fga1,[env.outputDir,Areas{1},filesep,namef1,'.pdf'],'pdf')    
    
    [hk,pk,ksstatk,cvk(a)] = kstest(allvalsg{1,1});%normality test
    [h2k,p2k,ksstat2k,cv2k(a)] = kstest(allvalsg{2,1});%normality test
    [h,p,ci,stats] = ttest2(allvalsg{1,1},allvalsg{2,1});%t student
    [pMW,hMW,statsMW] = ranksum(allvalsg{1,1},allvalsg{2,1});%mann whitney /ranksum

%     clearvars -except env a matDi
end



