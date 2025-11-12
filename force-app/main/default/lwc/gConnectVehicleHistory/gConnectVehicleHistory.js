import { LightningElement,  api, track  } from 'lwc';
import getVehicleHistory from '@salesforce/apex/VehicleManageController.getVehicleHistory';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';


export default class GConnectVehicleHistory extends LightningElement {
    @api recordId;
    @api vehicleData;
    @api mainContractorId;
    @track historyData; 
    @track historyDataAvailable = false;
    @track error;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track isLoading = false;
    @track showModal = true;

    connectedCallback() {
        // Log the values when the component is initialized
        console.log('Record Id:', this.recordId);
        console.log('Vehicle Data:', this.vehicleData);
        console.log('Main Contractor Id:', this.mainContractorId);
        // Fetch data when component is initialized
        this.fetchVehicleHistory();
    }

    fetchVehicleHistory() {
        if(!this.recordId) return;
        this.isLoading = true;

        getVehicleHistory({ vehicleId: this.recordId })
            .then(result => {
                console.log('Vehicle history:', result); // debug
                this.historyDataList = result;
                console.log('historyDataList:', this.historyDataList);
                
                this.historyDataList.forEach((item) => {
                    item.startDate = this.formatDate(item.Start_Date__c, false);
                    item.endDate = this.formatDate(item.End_Date__c, false);
                    item.vinNumber = item.Vehicle__r.VIN__c;
                    console.log('item.vinNumber-->', item.vinNumber);
                    
                });

                this.historyDataAvailable = result && result.length > 0;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                this.historyDataList = [];
                this.historyDataAvailable = false;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }


    handleCloseModal() {
        const closeEvent = new CustomEvent('callclosevieweditmethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);
    }

    formatDate(date, withTime) {
        if (date == null || date == undefined) {
            return '-';
        }
        if (withTime) {
            return new Date(date).toLocaleString('en-GB', {
                timeZone: 'Europe/London',
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                hour12: false
            });
        } else {
            return new Date(date).toLocaleString('en-GB', {
                timeZone: 'Europe/London',
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour12: false
            });
        }
    }
}