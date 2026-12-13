/* Set this to the folder containing your coursework CSV inputs. */
%let input_dir = /path/to/input;

/* ===============================
   QUESTION 1
   =============================== */

/* ============================================================
   IS529 UAS LAB - QUESTION 1
   AstraVanta Logistics KPI Performance Dashboard
   Descriptive Analytics for Shipment Performance
   Dataset: Operational_Performance.csv
   ============================================================ */

/* Input CSV in the directory configured at the top of this program. */
%let csv_path = &input_dir./Operational_Performance.csv;

/* IMPORT DATASET */
proc import datafile="&csv_path"
    out=work.operational_performance
    dbms=csv
    replace;
    guessingrows=max;
    getnames=yes;
run;

/* CEK STRUKTUR DATASET */
title "AstraVanta Logistics - Operational Performance Dataset Structure";
proc contents data=work.operational_performance;
run;

/* PREVIEW DATASET */
title "AstraVanta Logistics - Operational Performance Data Preview";
proc print data=work.operational_performance(obs=15);
run;

/* FORMAT DATA AGAR OUTPUT LEBIH RAPI */
proc datasets library=work nolist;
    modify operational_performance;
    format revenue profit shipping_cost comma14.2
           delivery_time_days delay_days 8.2
           on_time_rate_pct profit_margin_pct 8.2;
quit;

/* ============================================================
   REPORT 1: KPI SUMMARY
   ============================================================ */

proc sql;
    create table work.kpi_summary as
    select
        sum(shipment_count) as Total_Shipment format=comma12.,
        mean(delivery_time_days) as Avg_Delivery_Time format=8.2,
        mean(on_time_rate_pct) as On_Time_Rate format=8.2,
        mean(delay_days) as Avg_Delay format=8.2,
        sum(revenue) as Total_Revenue format=comma14.2,
        sum(profit) as Total_Profit format=comma14.2,
        mean(profit_margin_pct) as Profit_Margin format=8.2
    from work.operational_performance;
quit;

title "KPI Summary - AstraVanta Logistics";
proc print data=work.kpi_summary noobs label;
    label
        Total_Shipment = "Total Shipment"
        Avg_Delivery_Time = "Average Delivery Time"
        On_Time_Rate = "On-Time Rate (%)"
        Avg_Delay = "Average Delay"
        Total_Revenue = "Total Revenue"
        Total_Profit = "Total Profit"
        Profit_Margin = "Profit Margin (%)";
run;

/* ============================================================
   REPORT 2: TOTAL SHIPMENT BY REGION
   Comparison and ranking analysis
   ============================================================ */

proc sql;
    create table work.region_summary as
    select
        region,
        sum(shipment_count) as Total_Shipment format=comma12.,
        mean(delivery_time_days) as Avg_Delivery_Time format=8.2,
        mean(on_time_rate_pct) as On_Time_Rate format=8.2,
        mean(delay_days) as Avg_Delay format=8.2,
        sum(revenue) as Total_Revenue format=comma14.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.operational_performance
    group by region
    order by Total_Shipment desc;
quit;

title "Region Summary - Shipment Performance";
proc print data=work.region_summary noobs label;
    label
        region = "Region"
        Total_Shipment = "Total Shipment"
        Avg_Delivery_Time = "Average Delivery Time"
        On_Time_Rate = "On-Time Rate (%)"
        Avg_Delay = "Average Delay"
        Total_Revenue = "Total Revenue"
        Total_Profit = "Total Profit";
run;

title "Total Shipment by Region";
proc sgplot data=work.region_summary;
    hbar region / response=Total_Shipment datalabel categoryorder=respdesc;
    xaxis label="Total Shipment";
    yaxis label="Region";
run;

/* ============================================================
   REPORT 3: REVENUE AND PROFIT TREND BY MONTH
   Multi-measure trend analysis
   ============================================================ */

proc sql;
    create table work.monthly_summary as
    select
        shipment_month_num,
        shipment_month_label,
        sum(revenue) as Total_Revenue format=comma14.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.operational_performance
    group by shipment_month_num, shipment_month_label
    order by shipment_month_num;
quit;

title "Monthly Financial Summary";
proc print data=work.monthly_summary noobs label;
    label
        shipment_month_label = "Month"
        Total_Revenue = "Total Revenue"
        Total_Profit = "Total Profit";
run;

title "Revenue and Profit Trend by Month";
proc sgplot data=work.monthly_summary;
    series x=shipment_month_num y=Total_Revenue / markers lineattrs=(thickness=2);
    series x=shipment_month_num y=Total_Profit / markers lineattrs=(thickness=2);
    xaxis label="Month" integer values=(1 2 3 4 5 6);
    yaxis label="Amount";
    keylegend / title="Metric";
run;

/* ============================================================
   REPORT 4: SHIPMENT DISTRIBUTION BY MODE
   Distribution analysis
   ============================================================ */

proc sql;
    create table work.mode_summary as
    select
        shipment_mode,
        sum(shipment_count) as Total_Shipment format=comma12.,
        mean(delivery_time_days) as Avg_Delivery_Time format=8.2,
        mean(on_time_rate_pct) as On_Time_Rate format=8.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.operational_performance
    group by shipment_mode
    order by Total_Shipment desc;
quit;

title "Shipment Mode Summary";
proc print data=work.mode_summary noobs label;
    label
        shipment_mode = "Shipment Mode"
        Total_Shipment = "Total Shipment"
        Avg_Delivery_Time = "Average Delivery Time"
        On_Time_Rate = "On-Time Rate (%)"
        Total_Profit = "Total Profit";
run;

title "Shipment Distribution by Mode";
proc sgplot data=work.mode_summary;
    vbar shipment_mode / response=Total_Shipment datalabel;
    xaxis label="Shipment Mode";
    yaxis label="Total Shipment";
run;

/* ============================================================
   REPORT 5: OPERATIONAL SUMMARY BY REGION AND SHIPMENT MODE
   Detail decision support table
   ============================================================ */

proc sql;
    create table work.operational_summary as
    select
        region,
        shipment_mode,
        sum(shipment_count) as Total_Shipment format=comma12.,
        mean(delivery_time_days) as Avg_Delivery_Time format=8.2,
        mean(on_time_rate_pct) as On_Time_Rate format=8.2,
        mean(delay_days) as Avg_Delay format=8.2,
        sum(revenue) as Total_Revenue format=comma14.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.operational_performance
    group by region, shipment_mode
    order by region, shipment_mode;
quit;

title "Operational Summary by Region and Shipment Mode";
proc print data=work.operational_summary noobs label;
    label
        region = "Region"
        shipment_mode = "Shipment Mode"
        Total_Shipment = "Total Shipment"
        Avg_Delivery_Time = "Average Delivery Time"
        On_Time_Rate = "On-Time Rate (%)"
        Avg_Delay = "Average Delay"
        Total_Revenue = "Total Revenue"
        Total_Profit = "Total Profit";
run;

title;


Nama  : Christian Ronaldho
Kelas : CL
Mata Kuliah : IS529 - Advanced Big Data Analytics
Jenis File : SAS Studio Programming Code

/* ===============================
   QUESTION 2
   =============================== */

/* ============================================================
   IS529 UAS LAB - QUESTION 2
   AstraVanta Logistics Customer Opinion Detection Dashboard
   Text Analytics for Positive and Negative Customer Opinions
   Dataset: Customer_Feedback.csv
   ============================================================ */


%let csv_path = &input_dir./Customer_Feedback.csv;

/* IMPORT DATASET */
proc import datafile="&csv_path"
    out=work.customer_feedback
    dbms=csv
    replace;
    guessingrows=max;
    getnames=yes;
run;

/* CEK STRUKTUR DATASET */
title "AstraVanta Logistics - Customer Feedback Dataset Structure";
proc contents data=work.customer_feedback;
run;

/* PREVIEW DATASET */
title "AstraVanta Logistics - Customer Feedback Data Preview";
proc print data=work.customer_feedback(obs=15);
run;

/* FORMAT ANGKA AGAR OUTPUT LEBIH RAPI */
proc datasets library=work nolist;
    modify customer_feedback;
    format customer_rating 8.2
           sentiment_score 8.2
           feedback_count positive_count negative_count neutral_count comma12.;
quit;

/* ============================================================
   REPORT 1: CUSTOMER OPINION KPI SUMMARY
   ============================================================ */

proc sql;
    create table work.opinion_kpi_summary as
    select
        sum(feedback_count) as Total_Feedback format=comma12.,
        sum(positive_count) as Positive_Opinions format=comma12.,
        sum(negative_count) as Negative_Opinions format=comma12.,
        sum(neutral_count) as Neutral_Opinions format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        mean(sentiment_score) as Avg_Sentiment_Score format=8.2
    from work.customer_feedback;
quit;

title "Customer Opinion KPI Summary - AstraVanta Logistics";
proc print data=work.opinion_kpi_summary noobs label;
    label
        Total_Feedback = "Total Feedback"
        Positive_Opinions = "Positive Opinions"
        Negative_Opinions = "Negative Opinions"
        Neutral_Opinions = "Neutral Opinions"
        Avg_Customer_Rating = "Average Customer Rating"
        Avg_Sentiment_Score = "Average Sentiment Score";
run;

/* ============================================================
   REPORT 2: SENTIMENT DISTRIBUTION
   Detect positive, negative, and neutral opinions
   ============================================================ */

proc sql;
    create table work.sentiment_summary as
    select
        sentiment,
        sum(feedback_count) as Total_Feedback format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        mean(sentiment_score) as Avg_Sentiment_Score format=8.2
    from work.customer_feedback
    group by sentiment
    order by Total_Feedback desc;
quit;

title "Sentiment Distribution Summary";
proc print data=work.sentiment_summary noobs label;
    label
        sentiment = "Sentiment"
        Total_Feedback = "Total Feedback"
        Avg_Customer_Rating = "Average Customer Rating"
        Avg_Sentiment_Score = "Average Sentiment Score";
run;

title "Sentiment Distribution";
proc sgplot data=work.sentiment_summary;
    hbar sentiment / response=Total_Feedback datalabel categoryorder=respdesc;
    xaxis label="Total Feedback";
    yaxis label="Sentiment";
run;

/* ============================================================
   REPORT 3: ISSUE CATEGORY BY SENTIMENT
   Shows which service issues create positive or negative opinions
   ============================================================ */

proc sql;
    create table work.issue_sentiment_summary as
    select
        issue_category,
        sentiment,
        sum(feedback_count) as Total_Feedback format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        mean(sentiment_score) as Avg_Sentiment_Score format=8.2
    from work.customer_feedback
    group by issue_category, sentiment
    order by issue_category, sentiment;
quit;

title "Issue Category by Sentiment Summary";
proc print data=work.issue_sentiment_summary noobs label;
    label
        issue_category = "Issue Category"
        sentiment = "Sentiment"
        Total_Feedback = "Total Feedback"
        Avg_Customer_Rating = "Average Customer Rating"
        Avg_Sentiment_Score = "Average Sentiment Score";
run;

title "Issue Category by Sentiment";
proc sgplot data=work.issue_sentiment_summary;
    hbar issue_category / response=Total_Feedback
                          group=sentiment
                          groupdisplay=stack
                          datalabel;
    xaxis label="Total Feedback";
    yaxis label="Issue Category";
    keylegend / title="Sentiment";
run;

/* ============================================================
   REPORT 4: TOP KEYWORDS IN CUSTOMER FEEDBACK
   Shows dominant customer feedback keywords
   ============================================================ */

proc sql outobs=15;
    create table work.top_keywords as
    select
        main_keyword,
        sum(feedback_count) as Total_Feedback format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        mean(sentiment_score) as Avg_Sentiment_Score format=8.2
    from work.customer_feedback
    group by main_keyword
    order by Total_Feedback desc;
quit;

title "Top Keywords in Customer Feedback";
proc print data=work.top_keywords noobs label;
    label
        main_keyword = "Main Keyword"
        Total_Feedback = "Total Feedback"
        Avg_Customer_Rating = "Average Customer Rating"
        Avg_Sentiment_Score = "Average Sentiment Score";
run;

title "Top Keywords in Customer Feedback";
proc sgplot data=work.top_keywords;
    hbar main_keyword / response=Total_Feedback datalabel categoryorder=respdesc;
    xaxis label="Total Feedback";
    yaxis label="Main Keyword";
run;

/* ============================================================
   REPORT 5: OPINION SUMMARY BY REGION
   Shows positive and negative opinions by region
   ============================================================ */

proc sql;
    create table work.region_sentiment_summary as
    select
        region,
        sentiment,
        sum(feedback_count) as Total_Feedback format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        mean(sentiment_score) as Avg_Sentiment_Score format=8.2
    from work.customer_feedback
    group by region, sentiment
    order by region, sentiment;
quit;

title "Opinion Summary by Region and Sentiment";
proc print data=work.region_sentiment_summary noobs label;
    label
        region = "Region"
        sentiment = "Sentiment"
        Total_Feedback = "Total Feedback"
        Avg_Customer_Rating = "Average Customer Rating"
        Avg_Sentiment_Score = "Average Sentiment Score";
run;

title "Opinion Summary by Region and Sentiment";
proc sgplot data=work.region_sentiment_summary;
    vbar region / response=Total_Feedback
                  group=sentiment
                  groupdisplay=cluster
                  datalabel;
    xaxis label="Region";
    yaxis label="Total Feedback";
    keylegend / title="Sentiment";
run;

/* ============================================================
   REPORT 6: NEGATIVE OPINION PRIORITY
   Focuses only on negative feedback for business improvement
   ============================================================ */

proc sql;
    create table work.negative_opinion_priority as
    select
        issue_category,
        main_keyword,
        region,
        shipment_mode,
        sum(feedback_count) as Negative_Feedback format=comma12.,
        mean(customer_rating) as Avg_Customer_Rating format=8.2
    from work.customer_feedback
    where sentiment = "Negative"
    group by issue_category, main_keyword, region, shipment_mode
    order by Negative_Feedback desc;
quit;

title "Negative Opinion Priority for Service Improvement";
proc print data=work.negative_opinion_priority(obs=20) noobs label;
    label
        issue_category = "Issue Category"
        main_keyword = "Main Keyword"
        region = "Region"
        shipment_mode = "Shipment Mode"
        Negative_Feedback = "Negative Feedback"
        Avg_Customer_Rating = "Average Customer Rating";
run;
title;


Nama  : Christian Ronaldho
Kelas : CL
Mata Kuliah : IS529 - Advanced Big Data Analytics
Jenis File : SAS Studio Programming Code

/* ===============================
   QUESTION 3
   =============================== */

/* ============================================================
   IS529 UAS LAB - QUESTION 3
   AstraVanta Logistics Shipment Journey Path Analysis
   Visual Path Analytics for Decision Support
   Dataset: Shipment_Journey.csv
   ============================================================ */

%let csv_path = &input_dir./Shipment_Journey.csv;

/* IMPORT DATASET */
proc import datafile="&csv_path"
    out=work.shipment_journey
    dbms=csv
    replace;
    guessingrows=max;
    getnames=yes;
run;

/* CEK STRUKTUR DATASET */
title "AstraVanta Logistics - Shipment Journey Dataset Structure";
proc contents data=work.shipment_journey;
run;

/* PREVIEW DATASET */
title "AstraVanta Logistics - Shipment Journey Data Preview";
proc print data=work.shipment_journey(obs=24) noobs;
    var path_id shipment_id sequence_order path_stage path_event region
        shipment_mode shipment_status sentiment path_outcome decision_priority;
run;

/* FORMAT ANGKA */
proc datasets library=work nolist;
    modify shipment_journey;
    format delivery_time_days delay_days 8.2
           customer_rating 8.2
           revenue profit comma14.2
           path_weight comma12.;
quit;

/* ============================================================
   REPORT 1: PATH ROLE SUMMARY
   Menjelaskan struktur data untuk Path Analysis di SAS Viya
   Event = path_event
   Sequence Order = sequence_order
   Transaction Identifier = path_id
   Weight = path_weight
   ============================================================ */

proc sql;
    create table work.path_role_summary as
    select
        count(distinct path_id) as Total_Unique_Path format=comma12.,
        count(*) as Total_Path_Events format=comma12.,
        min(sequence_order) as First_Sequence,
        max(sequence_order) as Last_Sequence,
        sum(path_weight) as Total_Path_Weight format=comma12.
    from work.shipment_journey;
quit;

title "Path Role Summary";
proc print data=work.path_role_summary noobs label;
    label
        Total_Unique_Path = "Total Unique Path"
        Total_Path_Events = "Total Path Events"
        First_Sequence = "First Sequence"
        Last_Sequence = "Last Sequence"
        Total_Path_Weight = "Total Path Weight";
run;

/* ============================================================
   REPORT 2: PATH STAGE SUMMARY
   Melihat jumlah event pada setiap stage perjalanan shipment
   ============================================================ */

proc sql;
    create table work.path_stage_summary as
    select
        sequence_order,
        path_stage,
        path_event,
        sum(path_weight) as Total_Event format=comma12.
    from work.shipment_journey
    group by sequence_order, path_stage, path_event
    order by sequence_order, Total_Event desc;
quit;

title "Path Stage Summary";
proc print data=work.path_stage_summary(obs=30) noobs label;
    label
        sequence_order = "Sequence Order"
        path_stage = "Path Stage"
        path_event = "Path Event"
        Total_Event = "Total Event";
run;

/* ============================================================
   REPORT 3: DECISION PRIORITY SUMMARY
   Menunjukkan prioritas keputusan berdasarkan journey shipment
   ============================================================ */

proc sql;
    create table work.decision_priority_summary as
    select
        decision_priority,
        count(distinct path_id) as Total_Path format=comma12.,
        mean(delay_days) as Avg_Delay format=8.2,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.shipment_journey
    where sequence_order = 8
    group by decision_priority
    order by Total_Path desc;
quit;

title "Decision Priority Summary";
proc print data=work.decision_priority_summary noobs label;
    label
        decision_priority = "Decision Priority"
        Total_Path = "Total Path"
        Avg_Delay = "Average Delay"
        Avg_Customer_Rating = "Average Customer Rating"
        Total_Profit = "Total Profit";
run;

title "Decision Priority Summary";
proc sgplot data=work.decision_priority_summary;
    hbar decision_priority / response=Total_Path datalabel categoryorder=respdesc;
    xaxis label="Total Path";
    yaxis label="Decision Priority";
run;

/* ============================================================
   REPORT 4: ISSUE CATEGORY BY SENTIMENT
   Menunjukkan masalah yang muncul dalam journey dan opininya
   ============================================================ */

proc sql;
    create table work.issue_sentiment_summary as
    select
        issue_category,
        sentiment,
        count(distinct path_id) as Total_Path format=comma12.,
        mean(delay_days) as Avg_Delay format=8.2,
        mean(customer_rating) as Avg_Customer_Rating format=8.2
    from work.shipment_journey
    where sequence_order = 7
    group by issue_category, sentiment
    order by Total_Path desc;
quit;

title "Issue Category by Sentiment in Shipment Journey";
proc print data=work.issue_sentiment_summary noobs label;
    label
        issue_category = "Issue Category"
        sentiment = "Sentiment"
        Total_Path = "Total Path"
        Avg_Delay = "Average Delay"
        Avg_Customer_Rating = "Average Customer Rating";
run;

title "Issue Category by Sentiment";
proc sgplot data=work.issue_sentiment_summary;
    hbar issue_category / response=Total_Path
                          group=sentiment
                          groupdisplay=stack
                          datalabel;
    xaxis label="Total Path";
    yaxis label="Issue Category";
    keylegend / title="Sentiment";
run;

/* ============================================================
   REPORT 5: DECISION SUPPORT DETAIL
   Ringkasan region dan shipment mode untuk mendukung keputusan
   ============================================================ */

proc sql;
    create table work.decision_support_detail as
    select
        region,
        shipment_mode,
        decision_priority,
        count(distinct path_id) as Total_Path format=comma12.,
        mean(delivery_time_days) as Avg_Delivery_Time format=8.2,
        mean(delay_days) as Avg_Delay format=8.2,
        mean(customer_rating) as Avg_Customer_Rating format=8.2,
        sum(profit) as Total_Profit format=comma14.2
    from work.shipment_journey
    where sequence_order = 8
    group by region, shipment_mode, decision_priority
    order by decision_priority, Total_Path desc;
quit;

title "Decision Support Detail by Region, Shipment Mode, and Priority";
proc print data=work.decision_support_detail noobs label;
    label
        region = "Region"
        shipment_mode = "Shipment Mode"
        decision_priority = "Decision Priority"
        Total_Path = "Total Path"
        Avg_Delivery_Time = "Average Delivery Time"
        Avg_Delay = "Average Delay"
        Avg_Customer_Rating = "Average Customer Rating"
        Total_Profit = "Total Profit";
run;

title "High Priority Path by Region and Shipment Mode";
proc sgplot data=work.decision_support_detail;
    where decision_priority = "High Priority";
    vbar region / response=Total_Path
                  group=shipment_mode
                  groupdisplay=cluster
                  datalabel;
    xaxis label="Region";
    yaxis label="Total High Priority Path";
    keylegend / title="Shipment Mode";
run;

/* ============================================================
   REPORT 6: RECOMMENDED ACTION SUMMARY
   Menampilkan rekomendasi tindakan berdasarkan hasil path analysis
   ============================================================ */

proc sql;
    create table work.recommended_action_summary as
    select
        decision_priority,
        recommended_action,
        count(distinct path_id) as Total_Path format=comma12.,
        mean(delay_days) as Avg_Delay format=8.2,
        mean(customer_rating) as Avg_Customer_Rating format=8.2
    from work.shipment_journey
    where sequence_order = 8
    group by decision_priority, recommended_action
    order by Total_Path desc;
quit;

title "Recommended Action Summary from Path Analysis";
proc print data=work.recommended_action_summary noobs label;
    label
        decision_priority = "Decision Priority"
        recommended_action = "Recommended Action"
        Total_Path = "Total Path"
        Avg_Delay = "Average Delay"
        Avg_Customer_Rating = "Average Customer Rating";
run;

/* ============================================================
   REPORT 7: HIGH PRIORITY PATH DETAIL
   Fokus pada journey yang membutuhkan tindakan cepat
   ============================================================ */

proc sql;
    create table work.high_priority_path_detail as
    select
        path_id,
        shipment_id,
        region,
        shipment_mode,
        shipment_status,
        issue_category,
        main_keyword,
        sentiment,
        path_outcome,
        decision_priority,
        recommended_action,
        delay_days,
        customer_rating,
        profit
    from work.shipment_journey
    where sequence_order = 8
      and decision_priority = "High Priority"
    order by delay_days desc, customer_rating asc;
quit;

title "High Priority Path Detail";
proc print data=work.high_priority_path_detail(obs=20) noobs label;
    label
        path_id = "Path ID"
        shipment_id = "Shipment ID"
        region = "Region"
        shipment_mode = "Shipment Mode"
        shipment_status = "Shipment Status"
        issue_category = "Issue Category"
        main_keyword = "Main Keyword"
        sentiment = "Sentiment"
        path_outcome = "Path Outcome"
        decision_priority = "Decision Priority"
        recommended_action = "Recommended Action"
        delay_days = "Delay Days"
        customer_rating = "Customer Rating"
        profit = "Profit";
run;

title;


Nama  : Christian Ronaldho
Kelas : CL
Mata Kuliah : IS529 - Advanced Big Data Analytics
Jenis File : SAS Studio Programming Code

/* ===============================
   QUESTION 4
   =============================== */

/* ============================================================
   IS529 UAS LAB - QUESTION 4
   AstraVanta Logistics Visual Network Analysis
   Dataset: Service_Relationships.csv
   ============================================================ */

%let csv_path = &input_dir./Service_Relationships.csv;

/* IMPORT DATASET */
proc import datafile="&csv_path"
    out=work.service_relationships
    dbms=csv
    replace;
    guessingrows=max;
    getnames=yes;
run;

/* CEK STRUKTUR DATA */
title "AstraVanta Logistics - Service Relationships Dataset Structure";
proc contents data=work.service_relationships;
run;

title "AstraVanta Logistics - Service Relationships Data Preview";
proc print data=work.service_relationships(obs=20) noobs;
run;

/* ============================================================
   FIX NUMERIC COLUMNS
   Supaya kolom yang kebaca character bisa dipakai untuk SUM/MEAN
   ============================================================ */

data work.service_relationships_fix;
    set work.service_relationships;

    edge_weight_num = input(compress(vvalue(edge_weight), ","), best32.);
    avg_delay_days_num = input(compress(vvalue(avg_delay_days), ","), best32.);
    avg_delivery_time_days_num = input(compress(vvalue(avg_delivery_time_days), ","), best32.);
    on_time_rate_pct_num = input(compress(vvalue(on_time_rate_pct), ","), best32.);
    delayed_rate_pct_num = input(compress(vvalue(delayed_rate_pct), ","), best32.);
    negative_rate_pct_num = input(compress(vvalue(negative_rate_pct), ","), best32.);
    positive_rate_pct_num = input(compress(vvalue(positive_rate_pct), ","), best32.);
    avg_customer_rating_num = input(compress(vvalue(avg_customer_rating), ","), best32.);
    total_profit_num = input(compress(vvalue(total_profit), ","), best32.);

    if missing(edge_weight_num) then edge_weight_num = 0;
    if missing(avg_delay_days_num) then avg_delay_days_num = 0;
    if missing(avg_delivery_time_days_num) then avg_delivery_time_days_num = 0;
    if missing(on_time_rate_pct_num) then on_time_rate_pct_num = 0;
    if missing(delayed_rate_pct_num) then delayed_rate_pct_num = 0;
    if missing(negative_rate_pct_num) then negative_rate_pct_num = 0;
    if missing(positive_rate_pct_num) then positive_rate_pct_num = 0;
    if missing(avg_customer_rating_num) then avg_customer_rating_num = 0;
    if missing(total_profit_num) then total_profit_num = 0;

    format edge_weight_num comma12.
           avg_delay_days_num 8.2
           avg_delivery_time_days_num 8.2
           on_time_rate_pct_num 8.2
           delayed_rate_pct_num 8.2
           negative_rate_pct_num 8.2
           positive_rate_pct_num 8.2
           avg_customer_rating_num 8.2
           total_profit_num comma14.2;
run;

/* ============================================================
   REPORT 1: NETWORK ROLE SUMMARY
   ============================================================ */

proc sql;
    create table work.network_role_summary as
    select
        count(*) as Total_Edges format=comma12.,
        count(distinct source_node) as Total_Source_Nodes format=comma12.,
        count(distinct target_node) as Total_Target_Nodes format=comma12.,
        sum(edge_weight_num) as Total_Network_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Avg_Negative_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2
    from work.service_relationships_fix;
quit;

title "Network Role Summary";
proc print data=work.network_role_summary noobs label;
run;

/* ============================================================
   REPORT 2: TOP HIDDEN NETWORK CONNECTIONS
   ============================================================ */

proc sql;
    create table work.top_hidden_connections as
    select
        edge_label,
        relation_type,
        network_layer,
        sum(edge_weight_num) as Total_Connection_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Negative_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2
    from work.service_relationships_fix
    group by edge_label, relation_type, network_layer
    order by Total_Connection_Weight desc;
quit;

title "Top Hidden Network Connections";
proc print data=work.top_hidden_connections(obs=20) noobs label;
run;

title "Top Hidden Network Connections";
proc sgplot data=work.top_hidden_connections(obs=15);
    hbar edge_label / response=Total_Connection_Weight datalabel categoryorder=respdesc;
    xaxis label="Connection Weight";
    yaxis label="Network Connection";
run;

/* ============================================================
   REPORT 3: DECISION PRIORITY SUMMARY
   ============================================================ */

proc sql;
    create table work.decision_priority_summary as
    select
        decision_priority,
        sum(edge_weight_num) as Total_Connection_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Negative_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2,
        sum(total_profit_num) as Total_Profit format=comma14.2
    from work.service_relationships_fix
    group by decision_priority
    order by Total_Connection_Weight desc;
quit;

title "Decision Priority Summary";
proc print data=work.decision_priority_summary noobs label;
run;

title "Decision Priority Summary";
proc sgplot data=work.decision_priority_summary;
    hbar decision_priority / response=Total_Connection_Weight datalabel categoryorder=respdesc;
    xaxis label="Connection Weight";
    yaxis label="Decision Priority";
run;

/* ============================================================
   REPORT 4: NETWORK LAYER SUMMARY
   ============================================================ */

proc sql;
    create table work.network_layer_summary as
    select
        network_layer,
        sum(edge_weight_num) as Total_Connection_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Negative_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2
    from work.service_relationships_fix
    group by network_layer
    order by Total_Connection_Weight desc;
quit;

title "Network Layer Summary";
proc print data=work.network_layer_summary noobs label;
run;

title "Network Layer Summary";
proc sgplot data=work.network_layer_summary;
    hbar network_layer / response=Total_Connection_Weight datalabel categoryorder=respdesc;
    xaxis label="Connection Weight";
    yaxis label="Network Layer";
run;

/* ============================================================
   REPORT 5: SENTIMENT PATTERN SUMMARY
   ============================================================ */

proc sql;
    create table work.sentiment_pattern_summary as
    select
        sentiment_focus,
        sum(edge_weight_num) as Total_Connection_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Negative_Rate format=8.2,
        mean(positive_rate_pct_num) as Positive_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2
    from work.service_relationships_fix
    group by sentiment_focus
    order by Total_Connection_Weight desc;
quit;

title "Sentiment Pattern Summary";
proc print data=work.sentiment_pattern_summary noobs label;
run;

title "Sentiment Pattern Summary";
proc sgplot data=work.sentiment_pattern_summary;
    vbar sentiment_focus / response=Total_Connection_Weight datalabel;
    xaxis label="Sentiment Pattern";
    yaxis label="Connection Weight";
run;

/* ============================================================
   REPORT 6: HIGH PRIORITY HIDDEN PATTERNS
   ============================================================ */

proc sql;
    create table work.high_priority_patterns as
    select
        source_node,
        target_node,
        edge_label,
        relation_type,
        network_layer,
        edge_weight_num as Edge_Weight format=comma12.,
        avg_delay_days_num as Avg_Delay format=8.2,
        negative_rate_pct_num as Negative_Rate format=8.2,
        avg_customer_rating_num as Avg_Customer_Rating format=8.2,
        recommended_action
    from work.service_relationships_fix
    where decision_priority = "High Priority"
    order by Edge_Weight desc;
quit;

title "High Priority Hidden Patterns";
proc print data=work.high_priority_patterns(obs=20) noobs label;
run;

title "High Priority Hidden Patterns";
proc sgplot data=work.high_priority_patterns(obs=15);
    hbar edge_label / response=Edge_Weight datalabel categoryorder=respdesc;
    xaxis label="Connection Weight";
    yaxis label="High Priority Network Connection";
run;

/* ============================================================
   REPORT 7: RECOMMENDED ACTION SUMMARY
   ============================================================ */

proc sql;
    create table work.recommended_action_summary as
    select
        decision_priority,
        recommended_action,
        sum(edge_weight_num) as Total_Connection_Weight format=comma12.,
        mean(avg_delay_days_num) as Avg_Delay format=8.2,
        mean(negative_rate_pct_num) as Negative_Rate format=8.2,
        mean(avg_customer_rating_num) as Avg_Customer_Rating format=8.2
    from work.service_relationships_fix
    group by decision_priority, recommended_action
    order by Total_Connection_Weight desc;
quit;

title "Recommended Action Summary from Network Analysis";
proc print data=work.recommended_action_summary noobs label;
run;

title;


Nama  : Christian Ronaldho
Kelas : CL
Mata Kuliah : IS529 - Advanced Big Data Analytics
Jenis File : SAS Studio Programming Code

/* ===============================
   QUESTION 5
   =============================== */

/* ============================================================
   IS529 UAS LAB - QUESTION 5
   AstraVanta Logistics Recommendation Impact Dashboard
   Dataset: Improvement_Plan.csv
   ============================================================ */

%let csv_path = &input_dir./Improvement_Plan.csv;

/* IMPORT DATASET */
proc import datafile="&csv_path"
    out=work.improvement_plan_raw
    dbms=csv
    replace;
    guessingrows=max;
    getnames=yes;
run;

/* CEK STRUKTUR DATASET */
title "AstraVanta Logistics - Improvement Plan Dataset Structure";
proc contents data=work.improvement_plan_raw;
run;

title "AstraVanta Logistics - Improvement Plan Data Preview";
proc print data=work.improvement_plan_raw(obs=15) noobs;
run;

/* ============================================================
   FIX NUMERIC COLUMNS
   Nama variabel dibuat pendek agar tidak melebihi batas SAS 32 karakter
   ============================================================ */

data work.improvement_plan;
    set work.improvement_plan_raw;

    rec_count_n      = input(compress(vvalue(recommendation_count), ","), best32.);
    high_risk_n      = input(compress(vvalue(high_risk_flag), ","), best32.);
    risk_score_n     = input(compress(vvalue(business_risk_score), ","), best32.);
    benefit_score_n  = input(compress(vvalue(benefit_impact_score), ","), best32.);
    cust_rating_n    = input(compress(vvalue(customer_rating), ","), best32.);
    delay_n          = input(compress(vvalue(delay_days), ","), best32.);
    delivery_time_n  = input(compress(vvalue(delivery_time_days), ","), best32.);
    revenue_n        = input(compress(vvalue(revenue), ","), best32.);
    profit_n         = input(compress(vvalue(profit), ","), best32.);
    margin_pct_n     = input(compress(vvalue(profit_margin_pct), ","), best32.);
    delay_reduce_n   = input(compress(vvalue(potential_delay_reduction_days), ","), best32.);
    rating_gain_n    = input(compress(vvalue(potential_rating_gain), ","), best32.);
    sent_score_n     = input(compress(vvalue(sentiment_score), ","), best32.);
    tracking_freq_n  = input(compress(vvalue(web_tracking_frequency), ","), best32.);

    if missing(rec_count_n) then rec_count_n = 0;
    if missing(high_risk_n) then high_risk_n = 0;
    if missing(risk_score_n) then risk_score_n = 0;
    if missing(benefit_score_n) then benefit_score_n = 0;
    if missing(cust_rating_n) then cust_rating_n = 0;
    if missing(delay_n) then delay_n = 0;
    if missing(delivery_time_n) then delivery_time_n = 0;
    if missing(revenue_n) then revenue_n = 0;
    if missing(profit_n) then profit_n = 0;
    if missing(margin_pct_n) then margin_pct_n = 0;
    if missing(delay_reduce_n) then delay_reduce_n = 0;
    if missing(rating_gain_n) then rating_gain_n = 0;
    if missing(sent_score_n) then sent_score_n = 0;
    if missing(tracking_freq_n) then tracking_freq_n = 0;

    format rec_count_n comma12.
           high_risk_n comma12.
           risk_score_n 8.2
           benefit_score_n 8.2
           cust_rating_n 8.2
           delay_n 8.2
           delivery_time_n 8.2
           revenue_n comma14.2
           profit_n comma14.2
           margin_pct_n 8.2
           delay_reduce_n 8.2
           rating_gain_n 8.2
           sent_score_n 8.2
           tracking_freq_n 8.2;
run;

/* ============================================================
   REPORT 1: RECOMMENDATION IMPACT KPI SUMMARY
   ============================================================ */

proc sql;
    create table work.recommendation_kpi_summary as
    select
        sum(rec_count_n) as Total_Cases format=comma12.,
        sum(high_risk_n) as High_Risk_Shipments format=comma12.,
        mean(risk_score_n) as Avg_Business_Risk_Score format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact_Score format=8.2,
        mean(cust_rating_n) as Avg_Customer_Rating format=8.2,
        mean(delay_reduce_n) as Avg_Potential_Delay_Reduction format=8.2,
        mean(rating_gain_n) as Avg_Potential_Rating_Gain format=8.2
    from work.improvement_plan;
quit;

title "Recommendation Impact KPI Summary";
proc print data=work.recommendation_kpi_summary noobs label;
run;

/* ============================================================
   REPORT 2: BUSINESS RISK STATUS DISTRIBUTION
   ============================================================ */

proc sql;
    create table work.risk_status_summary as
    select
        business_risk_status,
        sum(rec_count_n) as Total_Cases format=comma12.,
        mean(risk_score_n) as Avg_Risk_Score format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact format=8.2,
        mean(cust_rating_n) as Avg_Customer_Rating format=8.2
    from work.improvement_plan
    group by business_risk_status
    order by Total_Cases desc;
quit;

title "Business Risk Status Distribution";
proc print data=work.risk_status_summary noobs label;
run;

title "Business Risk Status Distribution";
proc sgplot data=work.risk_status_summary;
    hbar business_risk_status / response=Total_Cases datalabel categoryorder=respdesc;
    xaxis label="Total Cases";
    yaxis label="Business Risk Status";
run;

/* ============================================================
   REPORT 3: RECOMMENDED ACTION BY TOTAL CASES
   ============================================================ */

proc sql;
    create table work.recommended_action_summary as
    select
        recommended_action,
        sum(rec_count_n) as Total_Cases format=comma12.,
        mean(risk_score_n) as Avg_Risk_Score format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact format=8.2,
        mean(delay_reduce_n) as Avg_Delay_Reduction format=8.2,
        mean(rating_gain_n) as Avg_Rating_Gain format=8.2
    from work.improvement_plan
    group by recommended_action
    order by Total_Cases desc;
quit;

title "Recommended Action Summary";
proc print data=work.recommended_action_summary noobs label;
run;

title "Recommended Action by Total Cases";
proc sgplot data=work.recommended_action_summary;
    hbar recommended_action / response=Total_Cases datalabel categoryorder=respdesc;
    xaxis label="Total Cases";
    yaxis label="Recommended Action";
run;

/* ============================================================
   REPORT 4: AVERAGE BENEFIT IMPACT BY REGION
   ============================================================ */

proc sql;
    create table work.region_benefit_summary as
    select
        region,
        sum(rec_count_n) as Total_Cases format=comma12.,
        mean(risk_score_n) as Avg_Risk_Score format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact format=8.2,
        mean(delay_reduce_n) as Avg_Delay_Reduction format=8.2,
        mean(rating_gain_n) as Avg_Rating_Gain format=8.2,
        mean(cust_rating_n) as Avg_Customer_Rating format=8.2
    from work.improvement_plan
    group by region
    order by Avg_Benefit_Impact desc;
quit;

title "Average Benefit Impact by Region";
proc print data=work.region_benefit_summary noobs label;
run;

title "Average Benefit Impact by Region";
proc sgplot data=work.region_benefit_summary;
    hbar region / response=Avg_Benefit_Impact datalabel categoryorder=respdesc;
    xaxis label="Average Benefit Impact Score";
    yaxis label="Region";
run;

/* ============================================================
   REPORT 5: HIGH RISK SHIPMENT DETAIL
   ============================================================ */

proc sql;
    create table work.high_risk_detail as
    select
        shipment_id,
        region,
        shipment_mode,
        shipment_status,
        issue_category,
        main_keyword,
        sentiment,
        cust_rating_n as Customer_Rating format=8.2,
        delay_n as Delay_Days format=8.2,
        business_risk_status,
        risk_score_n as Risk_Score format=8.2,
        benefit_score_n as Benefit_Impact format=8.2,
        recommended_action,
        service_benefit_impact
    from work.improvement_plan
    where business_risk_status = "High Risk"
    order by Risk_Score desc, Customer_Rating asc;
quit;

title "High Risk Shipment Detail";
proc print data=work.high_risk_detail(obs=25) noobs label;
run;

/* ============================================================
   REPORT 6: PRESCRIPTIVE ACTION SUMMARY
   ============================================================ */

proc sql;
    create table work.prescriptive_action_summary as
    select
        business_risk_status,
        recommended_action,
        service_benefit_impact,
        sum(rec_count_n) as Total_Cases format=comma12.,
        mean(delay_reduce_n) as Avg_Delay_Reduction format=8.2,
        mean(rating_gain_n) as Avg_Rating_Gain format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact format=8.2
    from work.improvement_plan
    group by business_risk_status, recommended_action, service_benefit_impact
    order by Avg_Benefit_Impact desc, Total_Cases desc;
quit;

title "Prescriptive Action Summary for Business Impact";
proc print data=work.prescriptive_action_summary noobs label;
run;

/* ============================================================
   REPORT 7: WHAT-IF PROFILE COMPARISON
   ============================================================ */

proc sql;
    create table work.what_if_profile as
    select
        business_risk_status,
        mean(delay_n) as Avg_Delay format=8.2,
        mean(cust_rating_n) as Avg_Customer_Rating format=8.2,
        mean(sent_score_n) as Avg_Sentiment_Score format=8.2,
        mean(tracking_freq_n) as Avg_Tracking_Frequency format=8.2,
        mean(risk_score_n) as Avg_Risk_Score format=8.2,
        mean(benefit_score_n) as Avg_Benefit_Impact format=8.2
    from work.improvement_plan
    group by business_risk_status
    order by Avg_Risk_Score desc;
quit;

title "What-If Profile Comparison by Business Risk Status";
proc print data=work.what_if_profile noobs label;
run;

title;
