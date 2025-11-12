import { LightningElement } from 'lwc';
import USER_ID from "@salesforce/user/Id";
import getContractorScoreGroups from '@salesforce/apex/MainContractorDashboardController.getContractorScoreGroups';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import ChartJs from '@salesforce/resourceUrl/ChartJsFile';
import { loadScript } from 'lightning/platformResourceLoader';

let averageScoreValue = 0;
export default class ComplianceScoreChart extends LightningElement {
    chart;
    chartjsInitialized = false;
    labels = [];
    values = [];
    scoreDetails = [];
    averageScore = 0;

    connectedCallback() {
        getUserContact({ userId: USER_ID })
            .then(contactId => {
                this.contactId = contactId;

                getContractorScoreGroups({ contactId: this.contactId })
                    .then(data => {
                        if (data) {
                            this.scoreDetails = data.scoreGroups.map(item => {
                                return {
                                    range: item.scoreRange,
                                    count: item.contractorCount,
                                    className: this.getIndicatorClass(item.scoreRange)
                                };
                            });

                            this.averageScore = data.averageScore; // Get the average score
                            averageScoreValue = this.averageScore;
                            // Prepare data for the chart
                            this.labels = this.scoreDetails.map(item => item.range);
                            this.values = this.scoreDetails.map(item => item.count);

                            if (this.chartjsInitialized) {
                                this.renderChart();
                            }
                        } else if (error) {
                            console.error('Error fetching contractor scores:', error);
                        }
                    });

            });
    }

    renderedCallback() {
        if (this.chartjsInitialized) {
            return;
        }
        this.chartjsInitialized = true;

        loadScript(this, ChartJs)
            .then(() => {
                if (this.labels.length && this.values.length) {
                    this.renderChart();
                }
            })
            .catch(error => {
                console.error('Error loading ChartJS:', error);
            });
    }

    renderChart() {
        if (this.chart) {
            this.chart.destroy();
        }
        var avgScoreText = this.template.querySelector('.overrideText');

        window.Chart.pluginService.register({
            beforeDraw: function (chart) {
                if (chart.chart.ctx.canvas.parentElement.classList.contains('summaryChart')) {
                    var width = chart.chart.width,
                        height = chart.chart.height,
                        ctx = chart.chart.ctx;

                    ctx.restore();
                    var fontSize = (height / 114).toFixed(2);
                    ctx.font = fontSize + "em sans-serif";
                    ctx.textBaseline = "middle";

                    var avgScore = averageScoreValue,
                        m = ctx.measureText(avgScore),
                        textX = Math.round((width - m.width) / 2),
                        textY = height / 2;

                    var d = Math.min(width, height);
                    var a = d / 2;

                    avgScoreText.style.left = (((width - a) / 2 - 1) | 0) + "px";
                    avgScoreText.style.top = (((height - a) / 2 - 1) | 0) + "px";
                    avgScoreText.style.width = a + "px";
                    avgScoreText.style.height = a + "px";

                    ctx.fillText(avgScore, textX, textY);
                    ctx.save();
                
                }

            }
        });
        const chartContainer = this.template.querySelector('.chart_container canvas');
        
        this.chart = new window.Chart(chartContainer, {
            type: 'doughnut',

            data: {
                labels: this.labels,
                datasets: [
                    {
                        data: this.values,
                        labels: this.labels,
                        backgroundColor: ['#F44336', '#F3C34A', '#1DC079'],
                        hoverBackgroundColor: ['#F44336', '#F3C34A', '#1DC079'],
                    },
                ],
            },
            options: {
                cutout: '88%',
                responsive: false,
                maintainAspectRatio: false,
                legend: {
                    display: false
                },
                tooltips: {
                    enabled: false
                },
                plugins: {

                }


            },
        });

    }

    getIndicatorClass(range) {
        switch (range) {
            case '10-39':
                return 'indicator_red';
            case '40-79':
                return 'indicator_yellow';
            case '80+':
                return 'indicator_green';
            default:
                return 'indicator-default';
        }
    }
}