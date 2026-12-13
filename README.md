# AstraVanta Logistics

A logistics dashboard connecting on-time delivery, shipment journeys, and customer feedback.

[Portfolio write-up](https://christian-ronaldho.vercel.app/proyek/astravanta-logistics/)

![AstraVanta SAS Viya dashboard with shipping KPIs and charts by region](assets/astravanta-dashboard.png)

*The SAS Viya dashboard tracks shipment volume, distribution, and on-time delivery.*

- **Project** · Individual project · Advanced Big Data Analytics · Semester 4
- **Tools** · SAS Studio, SAS Viya, Text Analytics

## Problem

The logistics team needed a way to compare delivery performance with customer-reported issues and identify where service improvements would matter most.

## Approach

- Prepared shipment data in SAS Studio and calculated regional KPIs for volume, delivery time, punctuality, and profit.
- Built a SAS Viya dashboard to compare those KPIs with customer sentiment.
- Traced events in the shipment journey and mapped relationships between complaint categories.

## Results

| Measure | Value |
| --- | --- |
| Shipments analyzed | ≈11,000 |
| On-time delivery | ≈51% |
| Mean delivery time | 3.4 days |

About half of shipments arrived on time. Tracking information received the most feedback overall. I recommended clearer tracking updates, fewer delays, and faster courier responses.

## SAS Studio workflow

The [coursework program](sas/logistics-analysis.sas) has five sections for operational performance, customer feedback, shipment journeys, service relationships and the improvement plan. Each section imports its own CSV and creates tables in the SAS `WORK` library. Assign `input_dir` at the top of the file to the directory that contains your copies of those inputs, then submit it in SAS Studio. The coursework input files and SAS Viya report are represented here by the preview and methodology.

Read the [customer feedback follow-up](https://github.com/christianronaldho/customer-feedback-sentiment-analysis) for a Python and SQL analysis of the complaint data.
