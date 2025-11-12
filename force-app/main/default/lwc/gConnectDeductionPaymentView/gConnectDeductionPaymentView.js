import {
    LightningElement,
    api,
    track
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import getDeductionPaymentData from '@salesforce/apex/DeductionController.getDeductionPaymentData';

export default class GConnectDeductionPaymentView extends LightningElement {

    @api recordId;
    @api contactId;
    @api deductionId;
    @api deductionData;

    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;

    @track paymentDataList = [];

    @track paymentLogsAvailiable = false;
    @track isLoading = true;



    // Life Cycle Methods ----------------------------------------------- //
    connectedCallback() {
        this.getPaymentData();
    }


    // Custom Events ----------------------------------------------- // 

    handleCloseModal(event) {
        const closeEvent = new CustomEvent('callcloseviewpaymentmethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);
    }

    // Custom Methods ----------------------------------------------- // 
    getPaymentData() {
        if (this.deductionId != null) {
            getDeductionPaymentData({
                    deductionId: this.deductionId
                })
                .then(result => {
                     console.log('✅ Apex result received:', result);
                    if (result != null && result.length != 0) {
                        this.paymentDataList = JSON.parse(JSON.stringify(result));
                        this.paymentLogsAvailiable = true;

                        for (let x in this.paymentDataList) {
                            this.paymentDataList[x].frmtPayAmount = this.formatAmount(this.paymentDataList[x].Payment_Amount__c);
                            this.paymentDataList[x].frmatPaymentDate = this.formatDate(this.paymentDataList[x].Payment_Date__c);
                        }
                     console.log('✅ Final paymentDataList after formatting:', this.paymentDataList);  
                    } else {
                        this.paymentLogsAvailiable = false;
                        this.paymentDataList = [];
                    }
                    this.isLoading = false;
                }).catch(error => {
                    console.error('Error while Fetching payment Data', error);
                    this.showErrorToast('Error while Fetching payment Data: ' + error);
                });
        }
    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error'
        }));
    }

    showSuccessToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success'
        }));
    }

    formatAmount(amount) {
        if (amount == null || isNaN(amount)) {
            return '0.00';
        }
        //return parseFloat(amount).toFixed(2);
        const rounded = Math.round((amount + Number.EPSILON) * 100) / 100;
        return rounded.toFixed(2);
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