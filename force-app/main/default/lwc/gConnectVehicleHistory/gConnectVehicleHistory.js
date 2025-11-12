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
    @api historyType;
    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track isAscending = true;
    @track historyDataList;
    ascIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    descIcon =`${HEADER_ICONS}/HeaderIcons/AscDsc.png`;

  

    get isDepotHistory() {
        return this.historyType === 'depot';
    }

    get isVehicleHistory() {
        return this.historyType === 'vehicle';
    }

    get modalTitle() {
        return this.historyType === 'depot'
            ? 'Depot Location History'
            : 'Vehicle Status History';
    }


    connectedCallback() {
        // Fetch data when component is initialized
        this.fetchVehicleHistory();
    }

    fetchVehicleHistory() {
        if (!this.recordId) return;
        this.isLoading = true;
        if (this.historyType === 'depot') {
            try {
                // ✅ If vehicleData is array (from backend)
                const vehicles = Array.isArray(this.vehicleData) ? this.vehicleData : [this.vehicleData];
                const depotHistory = [];

                vehicles.forEach(v => {
                    const historyList = v.history || [];
                    historyList.forEach(h => {
                        // Only use readable Depot names (not 18-char IDs)
                        const isId = val => /^[a-zA-Z0-9]{15,18}$/.test(val);
                        if (isId(h.OldValue) && isId(h.NewValue)) return;

                        const dateObj = new Date(h.CreatedDate);
                        depotHistory.push({
                            Id: h.Id,
                            Date: dateObj.toLocaleDateString('en-GB', {
                                year: '2-digit',
                                month: '2-digit',
                                day: '2-digit',
                                timeZone: 'Europe/London'
                            }),
                            DateValue: dateObj.getTime(),
                            OldDepot: h.OldValue || '-',
                            NewDepot: h.NewValue || '-'
                        });
                    });
                });

                // ✅ Sort latest first
                depotHistory.sort((a, b) => b.DateValue - a.DateValue);

                this.historyDataList = depotHistory;
                this.historyDataAvailable = depotHistory.length > 0;
                this.error = undefined;
            } catch (err) {
                console.error('Error processing depot history:', err);
                this.historyDataList = [];
                this.historyDataAvailable = false;
                this.error = err;
            } finally {
                this.isLoading = false;
            }
            return;
        }

        //  Vehicle History
        getVehicleHistory({ vehicleId: this.recordId })
            .then(result => {
                this.historyDataList = result || [];
                console.log('Vehicle historyDataList:', this.historyDataList);

                this.historyDataList.forEach(item => {
                    item.startDate = this.formatDate(item.Start_Date__c, false);
                    item.endDate = this.formatDate(item.End_Date__c, false);
                    item.vinNumber =item.Vehicle__r.VIN__c;
                });

                this.historyDataAvailable = this.historyDataList.length > 0;
                this.error = undefined;
            })
            .catch(error => {
                console.error('Error fetching vehicle history:', error);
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

    handleAscDscClick(event) {
        const fieldName = event.currentTarget.dataset.field;
        if (!fieldName) return;
        this.isAscending = !this.isAscending;
        const sortedData = [...this.historyDataList];
        sortedData.sort((a, b) => {
            if (fieldName === 'DateValue') {
                return this.isAscending
                    ? b.DateValue - a.DateValue
                    : a.DateValue - b.DateValue;
            }
            return 0;
        });
        this.historyDataList = JSON.parse(JSON.stringify(sortedData));
    }

}