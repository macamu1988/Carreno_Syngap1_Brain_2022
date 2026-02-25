% it calculates the psd during AUDITORY Evoked respones (5 and 10 KHz) in each brain area
env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\DATA\Syngap_Val*'); % ****  DATA DIRECTORY  ****
pathWN=('D:\MABEL\GDC\DATA\Syngap_Val\');
load([pathWN,'SYNGAP1_RestingState.mat']);
tpv=1;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
bandNorm='NoN';% 'all' 'hgm' high gamma = 80-100 'NoN' No Normalization
ttp='NoNorm';%'tpower'(total power) 'mpower' (mean power) 'NoNorm' (No Normalization)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

Nt='AllSexes';%CHANGE!%% Males 'FemalesHETE2'%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for gi=1:length(EEGdata)
    subject=EEGdata{1,gi}.subject;
    if subject(1)=='C'
        gic{gi}=gi;
        Ctrl{gi}=subject;
    elseif subject(1)=='S' 
            gis{gi}=gi;
            Syng{gi}=subject;
    end
end
group.Ctrl=EEGdata(~cellfun('isempty',Ctrl));
group.Syng=EEGdata(~cellfun('isempty',Syng));
Subjctrl=Ctrl(~cellfun('isempty',Ctrl))';
Subjsyn=Syng(~cellfun('isempty',Syng))';

fn=fieldnames(group);
% PSD parameters
fs = 1000;    
freqlimPlot = [1 100];
ylima=[0 2]; 
freqbound1=[35 55];
freqbound2=[65 100];%14 30 65 100
freqboundStr=num2str(freqbound1);
freqboundStr2=num2str(freqbound2);
Areas = {'F3g', 'F4d','LeftT','RightT', 'Frontal', 'Cz', 'Oz', 'Pz'};

for a=6:length(Areas)    

    for g=1:length(fn)% each group
        if g==1
            allsubjects=Subjctrl;
        elseif g==2
            allsubjects=Subjsyn;
        end
        f1=figure;
        for k=1:length(allsubjects) %each subject 
            Sj=allsubjects{k};
%             if all(Sj=='C051') || all(Sj=='C052')  || all(Sj=='S001') || all(Sj=='S003')%                
%                 continue 
%             end
            if all(Sj=='C004') && all(Areas{a}(1:2)=='Cz')
                continue
            end
            if all(Sj=='S003') && all(Areas{a}(1:2)=='Le')
                continue
            end
            %organize data 
            permArFreq=group.(fn{g}){1,k}.frequencies;                                  
            Sp=group.(fn{g}){1,k}.psd(a,:);
            if all(bandNorm=='all')
                [vale,NormI]=min(abs(permArFreq-2.5));
                [vale2,NormI2]=min(abs(permArFreq-100));               
            elseif all(bandNorm=='hgm')
                [vale,NormI]=min(abs(permArFreq-80));
                [vale2,NormI2]=min(abs(permArFreq-100));
            end

            if all(ttp=='tpower')
                TotalpowerBand=sum(Sp(NormI:NormI2));
                permArSpect=100*(Sp./TotalpowerBand);
            elseif all(ttp=='mpower')
                TotalpowerBand=mean(Sp(NormI:NormI2));
                permArSpect=100*(Sp./TotalpowerBand);
            elseif all(ttp=='NoNorm')
                permArSpect=Sp;
            end

                  
            [val,frbdIdx1]=min(abs(permArFreq-freqbound1(1)));
            [val2,frbdIdx2]=min(abs(permArFreq-freqbound1(2)));
            pxxband=permArSpect(frbdIdx1:frbdIdx2);
            pxxmean=mean(pxxband);
            
            [valb,frbdIdxb1]=min(abs(permArFreq-freqbound2(1)));
            [valb2,frbdIdxb2]=min(abs(permArFreq-freqbound2(2)));
            pxxbandb=permArSpect(frbdIdxb1:frbdIdxb2);
            pxxmeanb=mean(pxxbandb);

            plot(permArFreq, permArSpect,'LineWidth',2); hold on
            title(strcat(fn{g,1}, 'AllPatients-PSD-',Areas{a})); hold on            
            xlabel('Frequency (Hz)'); hold on
            ylabel('Power Spectrum (dB)'); hold on           

           % gather all freqs
           AUDFreqS{k,:}=permArFreq;
           %gather all spectrums
           AUDSpectS{k,:}=permArSpect;
           %gather all peaks for the frequency band and corresponding frequency
           AUDPeaksS{k,:}=pxxmean;
           AUDPeaksBa{k,:}=pxxmeanb;
          clear permArSpect permArFreq vfFreq frqPeak pxxpeak pxxmean base pxxcorrect pxxcorrectF pxxmeanb         
        end
                              
        IdxSubj=find(~cellfun(@isempty,AUDFreqS));
        AUDFreqM=cell2mat(AUDFreqS(IdxSubj));
        AUDSpectM=cell2mat(AUDSpectS(IdxSubj));
        AUDPeaksM=cell2mat(AUDPeaksS(IdxSubj));
        AUDPeaksBM=cell2mat(AUDPeaksBa(IdxSubj));
        AUDFreq{g,1}=AUDFreqM;
        %gather all spectrums
        AUDSpect{g,1}=AUDSpectM;
        %gather all peaks for the frequency band and corresponding frequency
        AUDPeaks{g,1}=AUDPeaksM;
        AUDPeaksB{g,1}=AUDPeaksBM;

        yLimits = get(gca,'YLim');  hold on%# Get the range of the y axis
%         ylim([0 yLimits(1,2)])
        legend(allsubjects)
        hold off
        ioFileSave([env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD-PT',Areas{a},'Ctx.fig'],f1);
        saveas(f1,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD-PT',Areas{a},'Ctx.png'],'png')
        saveas(f1,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD-PT',Areas{a},'Ctx.pdf'],'pdf')
        clear AUDPeaksM AUDSpectM AUDFreqM AUDFreqS AUDSpectS AUDPeaksS allsubjects AUDPeaksBM
    end 

    C={'b','r',[0 0.447 0.741],'b',[1 0.5 0.7],'m',[0.9 0.2 0.5]};%,[0 0.550 0.700][1 0.35 0.4]
    figPSD=figure;
    for pica=1:numel(fn)
        vfMFreqAreaStim1=AUDFreq{1,1}(1,:);
        MeanGroup=nanmean(AUDSpect{pica,:});
        stdG=nanstd(AUDSpect{pica,:})/sqrt(size(AUDSpect{pica,:},1));
        h1(2*pica-1)=plot(vfMFreqAreaStim1,MeanGroup,'color',C{pica},'LineWidth',1.5); hold on
        plot(vfMFreqAreaStim1,MeanGroup+stdG,':','color',C{pica});hold on
        plot(vfMFreqAreaStim1,MeanGroup-stdG,':','color',C{pica});hold on
        title(strcat('Mean PSD',Areas{a})); hold on            
        xlabel('Frequency (Hz)'); hold on
        ylabel('Power Spectrum (dB)'); hold on           
        xlim(freqlimPlot)
%         ylim(ylima)
    end
    groupe1=[AUDSpect{1,1}(:,:)];%;AUDSpect{1,1}(2,:);AUDSpect{1,1}(3,:)
    groupe2=[AUDSpect{2,1}(:,:)];%;AUDSpect{2,1}(2,:);AUDSpect{2,1}(3,:)
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);   
    dof=size(groupe1,1) + size(groupe2,1)-2;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    
    IdxSt=find (tpvalue);
    vals = zeros(length(vfMFreqAreaStim1),1);
    vals(IdxSt) =max(ylim);
    
    h=bar(vfMFreqAreaStim1,vals','FaceColor','b','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;
    
    legend([h1(1),h1(3),h(1)],fn{1},fn{2},'ctrl-syngap')
    ioFileSave([env.outputDir,  Nt, '/',bandNorm,'/',ttp,'/', 'Means-PSD-PT',Areas{a},'Ctx.fig'],figPSD);
    saveas(figPSD,[env.outputDir,  Nt, '/',bandNorm,'/',ttp,'/', 'Means-PSD-PT',Areas{a},'Ctx.png'],'png')
    saveas(figPSD,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', 'Means-PSD-PT',Areas{a},'Ctx.pdf'],'pdf')
    fig2=figure;
    for pica=1:numel(fn)
        PowerFB=AUDPeaks{pica,1};
        PowerFBMean=nanmean(PowerFB);
        M1(a,pica)=PowerFBMean;
        ste= nanstd(PowerFB)/sqrt(length(PowerFB));
        S1(a,pica)=ste;
        errorbar(pica,PowerFBMean,ste,'ok'); hold on        
        bar(pica,PowerFBMean,'barwidth',0.3,'FaceAlpha',0.4); hold on
        h1(2*pica-1)=scatter(pica*ones(length(PowerFB),1),PowerFB,[],C{pica},'filled'); hold on
        title(strcat('Mean Power', freqboundStr,Areas{a})); hold on            
        ylabel('Power (dB)'); hold on           

    end
    ylim([0 0.4])
    ax=gca;
    ax.YLabel.String =['Power' freqboundStr, 'Hz'];
    ax.XTick=[1:2];
    ax.XTickLabel =fn;
    ioFileSave([env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', 'Means-PowerFreqBand-PT',freqboundStr,Areas{a},'Ctx.fig'],fig2);
    saveas(fig2,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', 'Means-PowerFreqBand-PT',freqboundStr,Areas{a},'Ctx.png'],'png')
    saveas(fig2,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr,Areas{a},'Ctx.pdf'],'pdf')

        fig3=figure;%bars for the frequency band 2
    for pica=1:numel(fn)
        PowerFBb=AUDPeaksB{pica,1};
        PowerFBbMean=mean(PowerFBb);
        steb= std(PowerFBb)/sqrt(length(PowerFBb));
        M2(a,pica)=PowerFBbMean;
        S2(a,pica)=steb;
        errorbar(pica,PowerFBbMean,steb,'ok'); hold on        
        bar(pica,PowerFBbMean,'barwidth',0.3,'FaceAlpha',0.4); hold on
        h1(2*pica-1)=scatter(pica*ones(length(PowerFBb),1),PowerFBb,[],C{pica},'filled'); hold on
        title(strcat('Mean Power',freqboundStr2,Areas{a})); hold on            
        ylabel('Power (dB)'); hold on           

    end
    ax=gca;
    ax.YLabel.String =['Power', freqboundStr2, 'Hz'];
    ax.XTick=[1:length(fn)];
    ax.XTickLabel =fn;
    ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr2, Areas{a},'Ctx.fig'],fig3);
    saveas(fig3,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', 'Means-PowerFreqBand-PT',freqboundStr2,Areas{a},'Ctx.png'],'png')
    saveas(fig3,[env.outputDir, Nt, '/',bandNorm,'/',ttp,'/', 'Means-PowerFreqBand-PT',freqboundStr2,Areas{a},'Ctx.pdf'],'pdf')

%     y=[AUDPeaks{1,1};AUDPeaks{2,1};AUDPeaks{3,1};AUDPeaks{4,1};AUDPeaks{5,1};AUDPeaks{6,1}];
%     grA=[ones(length(AUDPeaks{1,1}),1);2*ones(length(AUDPeaks{2,1}),1);3*ones(length(AUDPeaks{3,1}),1)...
%         ;4*ones(length(AUDPeaks{4,1}),1) ;5*ones(length(AUDPeaks{5,1}),1) ;6*ones(length(AUDPeaks{6,1}),1)];
%     [p,t,stats,terms] = anovan(y,grA);
%     [c,m,h] = multcompare(stats);
    
    [hk,pk(a),ksstatk,cvk(a)] = kstest(AUDPeaks{1,1});
    [h2k,p2k(a),ksstat2k,cv2k(a)] = lillietest(AUDPeaks{2,1});
    [h,p(a),ci,stats(a)] = ttest2(AUDPeaks{1,1},AUDPeaks{2,1});
    [pMW(a),hMW,statsMW(a)] = ranksum(AUDPeaks{1,1},AUDPeaks{2,1});
    
    [hk,pkb(a),ksstatk,cvkb(a)] = kstest(AUDPeaksB{1,1});
    [h2k,p2kb(a),ksstat2k,cv2kb(a)] = lillietest(AUDPeaksB{2,1});
    [h,pb(a),ci,statsb(a)] = ttest2(AUDPeaksB{1,1},AUDPeaksB{2,1});
    [pMWb(a),hMW,statsMWb(a)] = ranksum(AUDPeaksB{1,1},AUDPeaksB{2,1});
% 
end

