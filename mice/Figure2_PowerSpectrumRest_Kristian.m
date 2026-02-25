% it calculates the psd during AUDITORY Evoked respones (5 and 10 KHz) in each brain area
env = envInit();
% Get a list of all "SYN___" folders .
matDi = dir('D:\MABEL\GDC\ANALYSIS\ball_tasks\input\PSD_RestingState\'); % ****  DATA DIRECTORY  ****
nameprocesfile='Process_RestingState.mat';% 'Process_PreCHIRP_0100.mat'
Areas={'AUD','Visual','PPC'};%'AUD','HIP'
tpv=1;%alpha value for stats ,1=0.03; 2=0.01
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
bandNorm='NoN';% 'all' 'hgm' high gamma = 80-100 'NoN' No Normalization
ttp='NoNorm';%'tpower'(total power) 'mpower' (mean power) 'NoNorm' (No Normalization)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%awake
% group.wtF=[{'SYN047-11'},{'SYN050-06'},{'SYN058-02'},{'SYN059-03'},{'SYN062-02'},{'SYN069-02'}];%];%];%
% group.wtM=[{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];%{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];%
% group.heF=[{'SYN051-05'},{'SYN061-02'},{'SYN066-06'},{'SYN067-01'},{'SYN068-03'},{'SYN070-01'}];%];%];%{'SYN051-04'}
% group.heM=[{'SYN064-02'},{'SYN048-01'},{'SYN057-07'},{'SYN055-02'},{'SYN053-08'}];%;%];,{'SYN065-01'},{'SYN063-01'}

Nt='all';%CHANGE!%%malefemale'FemalesHETE2'%%%%%%%%%%%%66-06%%%%%%%%59-02%%%%%%%%68-03%%%%62-05%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

group.wt=[{'SYN047-11'},{'SYN050-06'},{'SYN058-02'},{'SYN059-03'},{'SYN062-02'},{'SYN069-02'},{'SYN054-03'},{'SYN056-06'},{'SYN052-03'},{'SYN049-01'},{'SYN046-02'}];
group.het=[{'SYN051-05'},{'SYN061-02'},{'SYN066-06'},{'SYN067-01'},{'SYN068-03'},{'SYN070-01'},{'SYN064-02'},{'SYN048-01'},{'SYN057-07'},{'SYN055-02'},{'SYN053-08'}];
fn=fieldnames(group);
freqbound1=[35 55];%35-55 65-100 14 30
freqbound2=[65 100];
freqboundStr=mat2str(freqbound1);
freqboundStr2=mat2str(freqbound2);
freqlimPlot=[0 100];
ylimits=[0 20];

for a=1:length(Areas)
    for g=1:size(fn,1)% each group
        f1=figure;
        for k=1:length(group.(fn{g})) %each animal 
            ka=[];
            ga=[];
            animal=group.(fn{g}){k}(1:9);
            matD = dir(strcat(matDi(1).folder,'/',nameprocesfile));
            load(strcat(matD.folder,'/',matD.name));
            if length(fn)>2
                if g==1 
                    ka=k;
                    ga=1;
                elseif g==2 
                    ka=k+6;
                    ga=1;
                elseif g==3 
                    ka=k;
                    ga=2;   
                elseif g==4 
                    ka=k+6;
                    ga=2;   
                end
            else
                if g==1 
                    ka=k;
                    ga=1;
                elseif g==2 
                    ka=k;
                    ga=2;
                end
            end
            Sp=EEG{ka,ga}.psd(a,:);
            permArFreq=EEG{ka,ga}.frequencies;
            if all(bandNorm=='all')
                [vale,NormI]=min(abs(permArFreq-2));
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
            title(strcat(fn{g,1}, 'AllAnimals-PSD-',Areas{a})); hold on            
            xlabel('Frequency (Hz)'); hold on
            ylabel('Power Spectrum (dB)'); hold on           
           % gather all freqs
           AUDFreq{g,1}(k,:)=permArFreq';
           %gather all spectrums
           AUDSpect{g,1}(k,:)=permArSpect';
           %gather all peaks for the frequency band and corresponding frequency
           AUDPeaks{g,1}(k,:)=pxxmean;
           %gather all peaks for the frequency band and corresponding frequency
           AUDPeaksB{g,1}(k,:)=pxxmeanb;
          clear permArSpect permArFreq vfFreq frqPeak pxxpeak pxxmean pera pxxcorrect    
          
        end
        yLimits = get(gca,'YLim');  hold on%# Get the range of the y axis
        legend(group.(fn{g}))
        hold off
        ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD',Areas{a},'Ctx.fig'],f1);
        saveas(f1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD',Areas{a},'Ctx.png'],'png')
        saveas(f1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', fn{g,1},'AllAnimals-PSD',Areas{a},'Ctx.pdf'],'pdf')
%         close
    end

    C={'b','r','c','m',[0 0.447 0.741],[1 0.5 0.7],'r',[0.9 0.2 0.5]};%,[0 0.550 0.700][1 0.35 0.4],'b'
    figPSD=figure;% PSD in both groups
    for pica=1:numel(fn)
        vfMFreqAreaStim1=AUDFreq{1,1}(1,:);
        MeanGroup=mean(AUDSpect{pica,:});
        stdG=std(AUDSpect{pica,:})/sqrt(size(AUDSpect{pica,:},1));
        h1(2*pica-1)=plot(vfMFreqAreaStim1,MeanGroup,'color',C{pica},'LineWidth',1.5); hold on
        plot(vfMFreqAreaStim1,MeanGroup+stdG,':','color',C{pica});hold on
        plot(vfMFreqAreaStim1,MeanGroup-stdG,':','color',C{pica});hold on
        title(strcat('Mean PSD',bandNorm,ttp,Areas{a})); hold on            
        xlabel('Frequency (Hz)'); hold on
        ylabel('Power Spectrum'); hold on           
        xlim(freqlimPlot)   
        ylim(ylimits)
    end
    groupe1=[AUDSpect{1,1}(:,:)];%;AUDSpect{1,1}(2,:);AUDSpect{1,1}(3,:)
    groupe2=[AUDSpect{2,1}(:,:)];%;AUDSpect{2,1}(2,:);AUDSpect{2,1}(3,:)
%     groupe3=[AUDSpect{3,1}(:,:)];%;AUDSpect{2,1}(2,:);AUDSpect{2,1}(3,:)
%     groupe4=[AUDSpect{4,1}(:,:)];%;AUDSpect{2,1}(2,:);AUDSpect{2,1}(3,:)
    
    [tscore,~] = indepTtest(groupe1,groupe2,0,1);  
    dof=size(groupe1,1) + size(groupe2,1)-1;
    tpvalue=PlotTtestLine(tscore,dof,tpv);%plot and save figures    
    IdxSt=find (tpvalue);
    vals = zeros(length(vfMFreqAreaStim1),1);
    vals(IdxSt) =max(ylim);
    
%     [tscorep,~] = indepTtest(groupe2,groupe4,0,1);   
%     dofp=size(groupe2,1) + size(groupe4,1)-1;    
%     tpvaluep=PlotTtestLine(tscorep,dofp,tpv);%plot and save figures
%     IdxStp=find (tpvaluep);
%     valsp = zeros(length(vfMFreqAreaStim1),1);
%     valsp(IdxStp) =max(ylim);      
%     
    h=bar(vfMFreqAreaStim1,vals','FaceColor','r','EdgeAlpha',0);hold on
    h.FaceAlpha = 0.2;
%     ha=bar(vfMFreqAreaStim1,valsp','FaceColor','b','EdgeAlpha',0);
%     ha.FaceAlpha = 0.2;
    legend([h1(1),h1(3),h(1)],fn{1},fn{2},'t-test')
%     legend([h1(1),h1(3),h1(5),h1(7),h(1),ha(1)],fn{1},fn{2},fn{3},fn{4},'females','males')
    ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PSD',Areas{a},'Ctx.fig'],figPSD);
    saveas(figPSD,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PSD',Areas{a},'Ctx.png'],'png')
    saveas(figPSD,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PSD',Areas{a},'Ctx.pdf'],'pdf')
    
    fig2=figure;%bars for the frequency band 1
    for pica=1:numel(fn)
        PowerFB=AUDPeaks{pica,1};
        PowerFBMean=mean(PowerFB);
        ste= std(PowerFB)/sqrt(length(PowerFB));
        errorbar(pica,PowerFBMean,ste,'ok'); hold on        
        bar(pica,PowerFBMean,'barwidth',0.3,'FaceAlpha',0.4); hold on
        h1(2*pica-1)=scatter(pica*ones(length(PowerFB),1),PowerFB,[],C{pica},'filled'); hold on
        title(strcat('Mean Power', 'PT -',Areas{a})); hold on            
        ylabel('Power (dB)'); hold on           
    end
    ylim(ylimits)
    ax=gca;
    ax.YLabel.String =['Power', freqboundStr, 'Hz'];
    ax.XTick=[1:length(fn)];
    ax.XTickLabel =fn;
    ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr, Areas{a},'Ctx.fig'],fig2);
    saveas(fig2,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr,Areas{a},'Ctx.png'],'png')
    saveas(fig2,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr,Areas{a},'Ctx.pdf'],'pdf')
%     if freqbound2(1)>40
%        ylimits=[0 4]; 
%     end        
    fig3=figure;%bars for the frequency band 2
    for pica=1:numel(fn)

        PowerFBb=AUDPeaksB{pica,1};
        PowerFBbMean=mean(PowerFBb);
        steb= std(PowerFBb)/sqrt(length(PowerFBb));
        errorbar(pica,PowerFBbMean,steb,'ok'); hold on        
        bar(pica,PowerFBbMean,'barwidth',0.3,'FaceAlpha',0.4); hold on
        h1(2*pica-1)=scatter(pica*ones(length(PowerFBb),1),PowerFBb,[],C{pica},'filled'); hold on
        title(strcat('Mean Power', 'PT -',Areas{a})); hold on            
        ylabel('Power (dB)'); hold on           
    end
    ylim(ylimits)
    ax=gca;
    ax.YLabel.String =['Power', freqboundStr2, 'Hz'];
    ax.XTick=[1:length(fn)];
    ax.XTickLabel =fn;
    ioFileSave([env.outputDir,Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr2, Areas{a},'Ctx.fig'],fig3);
    saveas(fig3,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr2,Areas{a},'Ctx.png'],'png')
    saveas(fig3,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/','Means-PowerFreqBand-PT',freqboundStr2,Areas{a},'Ctx.pdf'],'pdf')
    
    AUDPeaksBA{a}=AUDPeaksB;
    AUDPeaksA{a}=AUDPeaks;
end

AllspikesAg=[];
g2=[];
g3=[]; 
g4=[];
    for tos=1:length(Areas) %areas
        AllspikesA=[];
        IdANova3=[];
        g2a=[];
        g3a=[];
        g4a=[];
        fig1 = figure;

        for g=1:size(AUDPeaksA{tos},1)%group
            AllspikesA=[AllspikesA;AUDPeaksA{tos}{g,1}];  
            IdANova3=[IdANova3;ones(length(AUDPeaksA{tos}{g,1}),1)*g];
            g2a=[g2a;repmat(fn{g}(1:2),length(AUDPeaksA{tos}{g,1}),1)];
            g3a=[g3a;tos*ones(length(AUDPeaksA{tos}{g,1}),1)];
            g4a=[g4a;repmat(fn{g}(end),length(AUDPeaksA{tos}{g,1}),1)];
            mean1=nanmean(AUDPeaksA{tos}{g,1});
            Meanall(tos,g)=nanmean(AUDPeaksA{tos}{g,1});
            ste1=nanstd(AUDPeaksA{tos}{g,1})/sqrt(length(AUDPeaksA{tos}{g,1}));
            SAAall(tos,g)=ste1;
            [hk,pkb(tos,g),ksstatk,cvkb(a)] = kstest(AUDPeaksBA{tos}{g,1});
            h1(2*g-1)=bar(g,mean1,'FaceColor',C{g});hold on    
            errorbar(g,mean1,ste1,'.k');hold on  
            idff=ones(length(AUDPeaksA{tos}{g,1}),1)*g;
            plot(idff,AUDPeaksA{tos}{g,1},'.','MarkerSize', 15,'Color','k')  
            scatter(idff,AUDPeaksA{tos}{g,1},[],'k','filled'); hold on
        end
        title(strcat(freqboundStr,Areas{tos}));
        ax=gca;
        ax.YLabel.String = 'events (evt/min)';
        ax.XTick=[1:length(fn)];% 3 4 
        ax.XTickLabel=[fn];%,fn(3),fn(4)
        ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr,Areas{tos},'.fig'],fig1);
        saveas(fig1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr,Areas{tos},'.png'],'png')
        saveas(fig1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr,Areas{tos},'.eps'],'epsc')
        
        if length(fn)>2
            [pAm,tblAm{tos},statsAm] = anovan(AllspikesA,{g2a,g4a},'model','interaction','varnames',{'genotype','sex'});%g1);%
            [comparison{tos},means,h,gnames] = multcompare(statsAm,'Dimension',[1 2]);%'genotype','by','sex');
            AllspikesAg=[AllspikesAg;AllspikesA];
            g2=[g2;g2a];
            g3=[g3;g3a]; 
            g4=[g4;g4a];        
            [pM{tos},hM,statsM{tos}] = ranksum(AUDPeaksA{tos}{2,1},AUDPeaksA{tos}{4,1},'method','approximate' );%mann whitney /ranksum
            [pf{tos},hf,statsf{tos}] = ranksum(AUDPeaksA{tos}{1,1},AUDPeaksA{tos}{3,1},'method','approximate');%mann whitney /ranksum
        end
        [pa1{tos},ha1,statsa1{tos}] = ranksum(AUDPeaksA{tos}{1,1},AUDPeaksA{tos}{2,1},'method','approximate' );%mann whitney /ranksum
    end
    [pAm,tblAm{tos},statsAm] = anovan(AllspikesAg,{g2,g3,g4},'model','interaction','varnames',{'genotype','areas','sex'});%g1);%
    [comparison{tos},means,h,gnames] = multcompare(statsAm,'Dimension',[1 3]);%'genotype','by','sex');

    %second band

    for tos=1:length(Areas) %areas
        AllspikesA=[];
        IdANova3=[];
        g2a=[];
        g3a=[];
        g4a=[];
        fig1 = figure;

        for g=1:size(AUDPeaksBA{tos},1)%group
            AllspikesA=[AllspikesA;AUDPeaksBA{tos}{g,1}];  
            IdANova3=[IdANova3;ones(length(AUDPeaksBA{tos}{g,1}),1)*g];
            g2a=[g2a;repmat(fn{g}(1:2),length(AUDPeaksBA{tos}{g,1}),1)];
            g3a=[g3a;tos*ones(length(AUDPeaksBA{tos}{g,1}),1)];
            g4a=[g4a;repmat(fn{g}(end),length(AUDPeaksBA{tos}{g,1}),1)];
            mean1=nanmean(AUDPeaksBA{tos}{g,1});            
            Meanall(tos,g)=nanmean(AUDPeaksBA{tos}{g,1});
            ste1=nanstd(AUDPeaksBA{tos}{g,1})/sqrt(length(AUDPeaksBA{tos}{g,1}));
            SAAall(tos,g)=ste1;
            [hk,pkb(tos,g),ksstatk,cvkb(a)] = kstest(AUDPeaksBA{tos}{g,1});
            h1(2*g-1)=bar(g,mean1,'FaceColor',C{g});hold on    
            errorbar(g,mean1,ste1,'.k');hold on  
            idff=ones(length(AUDPeaksBA{tos}{g,1}),1)*g;
            plot(idff,AUDPeaksBA{tos}{g,1},'.','MarkerSize', 15,'Color','k')  
            scatter(idff,AUDPeaksBA{tos}{g,1},[],'k','filled'); hold on
        end
        title(strcat(freqboundStr2,Areas{tos}));
        ax=gca;
        ax.YLabel.String = 'events (evt/min)';
        ax.XTick=[1:length(fn)];% 3 4 
        ax.XTickLabel=[fn];%,fn(3),fn(4)
        ioFileSave([env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr2,Areas{tos},'.fig'],fig1);
        saveas(fig1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr2,Areas{tos},'.png'],'png')
        saveas(fig1,[env.outputDir, Nt,'/',bandNorm,'/',ttp,'/', freqboundStr2,Areas{tos},'.eps'],'epsc')
        
        if length(fn)>2
        [pAm,tblAm{tos},statsAm] = anovan(AllspikesA,{g2a,g4a},'model','interaction','varnames',{'genotype','sex'});%g1);%
        [comparison{tos},means,h,gnames] = multcompare(statsAm,'Dimension',[1 2]);%'genotype','by','sex');
        [pM{tos},hM,statsM{tos}] = ranksum(AUDPeaksBA{tos}{2,1},AUDPeaksBA{tos}{4,1},'method','approximate' );%mann whitney /ranksum
        [pf{tos},hf,statsf{tos}] = ranksum(AUDPeaksBA{tos}{1,1},AUDPeaksBA{tos}{3,1},'method','approximate');%mann whitney /ranksum
        end
        [p2{tos},h2,stats2{tos}] = ranksum(AUDPeaksBA{tos}{1,1},AUDPeaksBA{tos}{2,1},'method','approximate' );%mann whitney /ranksum
        [ht,pt{tos},cit,statst{tos}] = ttest2(AUDPeaksBA{tos}{1,1},AUDPeaksBA{tos}{2,1});%mann whitney /ranksum
        clear h1
    end

    


