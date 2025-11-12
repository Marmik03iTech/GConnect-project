import { LightningElement,track } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import ChartJsFile from '@salesforce/resourceUrl/ChartJsFile';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

export default class GConnectDriverPerfomance extends LightningElement {
        @track activeTab = 'routes';
        @track showRoutesFulfilled = false;
        @track showContractorPayments = false;
        @track showContractorsOnboarded = false;
        selectedTabLabel
        @track eventIcon = `${HEADER_ICONS}/HeaderIcons/EventIcon.png`;
        @track dropdownIcon = `${HEADER_ICONS}/HeaderIcons/DropdownIcon.png`;
    
        chart;
        chartJsInitialized = false;
        tabs = [
            { id: 1, label: "Routes Fulfilled", isActive: true },
            { id: 2, label: "Contractor Payments", isActive: false },
            { id: 3, label: "Contractors Onboarded", isActive: false }
        ]
    
    
        renderedCallback() {
            const element = this.template.querySelector('[data-tab="' + this.selectedTabLabel + '"]');
            if (element) {
                element.classList.add('selectedTab');
            } else {
            }
        }
        connectedCallback() {
            loadScript(this, ChartJsFile)
                .then(() => {
                    this.renderChart();
                })
                .catch((error) => {
                    console.error('Error loading ChartJS', error);
                });
                this.showRoutesFulfilled = true;
        }
    
        handleTabChange(event) {
            this.selectedTabLabel = event.target.dataset.tab;
            this.tabs.forEach(tab => {
                this.isActive = tab.label === this.selectedTabLabel;
            });
    
            const tabItems = this.template.querySelectorAll('.tab');
            tabItems.forEach(item => item.classList.remove('selectedTab'));
            event.currentTarget.classList.add('selectedTab');
    
            if (this.selectedTabLabel === 'Routes Fulfilled') {
                this.renderChart();
                this.showRoutesFulfilled = true;
                this.showContractorPayments = false;
                this.showContractorsOnboarded = false;
            }
            else if (this.selectedTabLabel === 'Contractor Payments') {
                this.showRoutesFulfilled = false;
                this.showContractorPayments = true;
                this.showContractorsOnboarded = false;
            }
            else if (this.selectedTabLabel === 'Contractors Onboarded') {
                this.showRoutesFulfilled = false;
                this.showContractorPayments = false;
                this.showContractorsOnboarded = true;
            }
        }
    
        renderChart() {
            const canvas = this.template.querySelector('.chart');
            if (!canvas) {
                return;
            }
            const ctx = canvas.getContext('2d');
    
            if (this.chart) {
                this.chart.destroy();
            }
    
            const data = this.getHardcodedData();
            const weeks = data.map(item => item.week);
            const values = data.map(item => item.routes);
    
            this.chart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: weeks,
                    datasets: [
                        {
                            label: undefined,
                            data: values,
                            borderColor: 'rgba(117, 215, 234, 1)',
                            fill: false,
                            lineTension: 0 // To make lines straight
                        },
                    ],
                },
                options: {
                    scales: {
                        yAxes: [
                            {
                                ticks: {
                                    beginAtZero: true,
                                    max: 400
                                },
                            },
                        ],
                        xAxes: [
                            {
                                gridLines: {
                                    display: false,
                                },
                            },
                        ],
                    },
                    legend: {
                        display: false // Hide the legend to remove the label
                    }
                },
            });
        }
    
        getHardcodedData() {
            return [
                { week: 'WK27', routes: 400 },
                { week: 'WK28', routes: 25 },
                { week: 'WK29', routes: 200 },
                { week: 'WK30', routes: 25 },
                { week: 'WK31', routes: 310 },
                { week: 'WK32', routes: 120 },
                { week: 'WK33', routes: 200 },
                { week: 'WK34', routes: 0 },
                { week: 'WK35', routes: 400 },
                { week: 'WK36', routes: 100 },
                { week: 'WK37', routes: 0 },
                { week: 'WK38', routes: 100 },
                { week: 'WK39', routes: 320 }
            ];
        }
}