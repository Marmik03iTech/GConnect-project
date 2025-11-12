import {
    LightningElement,
    api,
    track,
    wire
} from 'lwc';
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

import getAssociateEndUserWithApp from '@salesforce/apex/IncidentController.getAssociateEndUserWithApp';
import getAssocDepotWithAppEndUser from '@salesforce/apex/IncidentController.getAssocDepotWithAppEndUser';
import getDriverandMCdata from '@salesforce/apex/IncidentController.getDriverAndMCdata';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';

import getStatusWiseVatPercentage from '@salesforce/apex/DeductionController.getStatusWiseVatPercentage';
import getDeductionConfigByMainContractor from '@salesforce/apex/DeductionController.getDeductionConfigByMainContractor';
import getIncidentList from '@salesforce/apex/DeductionController.getIncidentList';
import createDeduction from '@salesforce/apex/DeductionController.createDeduction';
import checkAvaliableIncident from '@salesforce/apex/DeductionController.checkAvaliableIncident';





export default class GConnectDriverDeductionCreate extends LightningElement {


    @api recordId;
    @api contactId;
    @api linkedIncident = {};
    @api withIncident = false;

    @track evidenceUploadIcon = `${HEADER_ICONS}/HeaderIcons/EvidenceUpload.png`;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track successArrow = `${HEADER_ICONS}/HeaderIcons/SuccessArrow.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    @track status_options = [];
    @track dedType_options = [];
    @track endUser_options = [];
    @track depot_options = [];
    @track incident_options = [];
    @track allIncidentOptions = [];
    @track statusWiseVATList = [];
    @track associateList = [];
    @track uploadedImages = [];

    @track driverName;
    @track accountId;
    @track mainContractorName;
    @track mainContractorId;
    @track selectedEndUserId;
    @track selectedDepotId;
    @track insertedDedId;
    @track insertedDedName;


    @track uploadedFileCount = 0;
    @track totalFileSize = 0;

    @track errorInFileUpload = false;
    @track isFooterDisable = false;
    @track allDataValid = false;
    @track vatAmountEnabled = false;
    @track isFileModuleError = false;
    @track isLoading = false;
    @track isDeductionInputModalOpen = true;
    @track isSuccessModalOpen = false;
    @track showIncidentWarnMsg = false;

    @track deductionDetails = {};



    // Wired Methods ----------------------------------------------- //
    @wire(getMultiplePicklistValues, {
        objectName: 'Deduction__c',
        fieldNames: ['Status__c', 'Deduction_Type__c']
    })
    wiredPicklistOptions({
        error,
        data
    }) {
        if (data) {
            if (data.Status__c) {
                this.status_options = data.Status__c.map(value => {
                    return {
                        label: value,
                        value: value
                    };
                });

            }
            if (data.Deduction_Type__c) {
                this.dedType_options = data.Deduction_Type__c.map(value => {
                    return {
                        label: value,
                        value: value
                    };
                });
            }

        } else if (error) {
            console.error('Error in getting Picklist Values:', error);
        }
    }

    @wire(getStatusWiseVatPercentage)
    wiredVatSettings({
        error,
        data
    }) {
        if (data) {
            this.statusWiseVATList = data.map(item => ({
                label: item.MasterLabel,
                vat: item.VAT__c
            }));
        } else if (error) {
            console.error('Error loading VAT settings:', error);
        }
    }

    @wire(getDeductionConfigByMainContractor, {
        recordId: '$recordId'
    })
    wiredAssociates({
        error,
        data
    }) {
        if (data) {
            this.associateList = data;
        } else if (error) {
            console.error('Error loading Associate data:', error);
        }
    }

    // Life Cycle Methods ----------------------------------------------- //
    connectedCallback() {
        
        
        const style = document.createElement('style');
        style.innerText = `
                    .inputbold lightning-input label, .toggleLabel {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    } 
                    .inputbold lightning-combobox label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }   
                    .inputbold lightning-datetimepicker legend {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }
                    .inputbold lightning-textarea label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }
                    .inputbold lightning-input .slds-form-element__label {
                        font-weight: bold !important;
                        color:var(--color-primary) !important;
                        font-size: 13px !important;
                    }          
            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);

        if (this.recordId != null) {

            getDriverandMCdata({
                    recordId: this.recordId,
                    contactId: this.contactId
                })
                .then(result => {
                    this.mainContractorName = result.MCAccountName;
                    this.mainContractorId = result.MCAccountId;
                    this.driverName = result.AccountName;
                    this.accountId = result.AccountId;
                })
                .catch(error => {
                    console.error('Error while getting the Driver and Main Contractor Name :', error);
                });

            getAssociateEndUserWithApp({
                    recordId: this.recordId
                })
                .then(data => {
                    this.endUser_options = data.map(item => ({
                        label: item.Name,
                        value: item.End_User__c
                    }));
                })
                .catch(error => {
                    console.error('Error while getting the end users list:', error);
                });
            setTimeout(() => {
                if (this.withIncident) {
                    this.getLinkedIncidentDetails();
                }
            }, 1000);
        }
    }

    // Custom Events ----------------------------------------------- // 

    handleCloseModal(event) {
        this.isDeductionInputModalOpen = false;
        this.isSuccessModalOpen = false;
        const closeEvent = new CustomEvent('callclosemethod', {
            detail: 'close',
            bubbles: true,
            composed: true
        })
        this.dispatchEvent(closeEvent);
    }

    handleInputChange(event) {
        
        const fieldName = event.target.name;
        let fieldValue;
        console.log('fieldName-->', fieldName);
        if (event.target.type === 'checkbox' || event.target.type === 'toggle') {
            fieldValue = event.target.checked;
        } else {
            fieldValue = event.target.value.trim();
        }
        if (fieldName === 'endUser') {
            if (fieldValue != null) {
                this.selectedEndUserId = fieldValue;
                this.getDepotPicklist(this.selectedEndUserId);
                if (this.deductionDetails.hasOwnProperty('depot')) {
                    delete this.deductionDetails.depot;
                }
                if (this.associateList != null && this.selectedEndUserId != null ) {
                    this.getMinPercentageAndAmount(this.selectedEndUserId);
                }
            }
        } else if (fieldName === 'depot') {
            if (this.depot_options.length <= 0) {
                event.target.setCustomValidity('No Depot associate with selected End User.');
            }
            this.selectedDepotId = fieldValue;

            this.incident_options = [{
                label: 'None',
                value: null
            }];
            if (this.withIncident == false) {
                this.getIncidentPicklist();
            }

            /*if (this.associateList != null && this.selectedEndUserId != null && this.selectedDepotId != null) {
                this.getMinPercentageAndAmount(this.selectedEndUserId, this.selectedDepotId);
            }*/
            event.target.reportValidity();
            if (!event.target.checkValidity()) {
                event.target.focus();
            }
        } else if (fieldName === 'dateOfDeduction') {
            const selectedDate = new Date(fieldValue);
            const today = new Date();
            if (selectedDate < today) {
                event.target.setCustomValidity('Only Future Dates are allowed.');
            } else if (selectedDate === '') {
                event.target.setCustomValidity('This field cannot be empty.');
            } else {
                event.target.setCustomValidity('');
            }
            event.target.reportValidity();
            if (!event.target.checkValidity()) {
                event.target.focus();
            }
        } else if (fieldName === 'dedType') {
            this.selectedDedType = fieldValue;
            // this.incident_options = this.allIncidentOptions.filter(
            //     option => option.label.includes(this.selectedDedType)
            // );
            this.incident_options = [
                { label: 'None', value: '' },
                ...this.allIncidentOptions.filter(
                    option => option.label.includes(this.selectedDedType)
                )
            ];

            this.deductionDetails.isVatApplicable = false;
            this.deductionDetails.vatAmount = 0;
            this.showIncidentWarnMsg = false; 
        } else if (fieldName === 'incidentId') {
            console.log('fieldValue-->', fieldValue);
            if(fieldValue == null || fieldValue == '' ){
                this.showIncidentWarnMsg =  false;
            }else{
                this.checkSelectedIncidentAvaliable(fieldValue);
            }
        } else if (fieldName === 'isVatApplicable') {
            if (fieldValue == true) {
                //this.vatAmountEnabled = true;
                const vatAmountObj = this.statusWiseVATList.find(item => item.label === this.selectedDedType);
                this.deductionDetails.vatAmount = vatAmountObj.vat; //(vatAmount.value/100) * this.deductionDetails.amount;
            } else {
                //this.vatAmountEnabled = false;
                this.deductionDetails.vatAmount = 0;
            }
            if (fieldValue == null || fieldValue == '' || fieldValue == undefined) {
                this.deductionDetails.isVatApplicable = false;
            }
        }else if (fieldName === 'deductAllOutstanding') {
            if (fieldValue  == true) {
                this.deductionDetails.isPaused = false;
                this.deductionDetails.isPausedDisable = true;
            }else{
                this.deductionDetails.isPausedDisable = false;
            }
        } else if (fieldName === 'isPaused') {
            if (fieldValue == null || fieldValue == '' || fieldValue == undefined) {
                this.deductionDetails.isPaused = false;
            }
        }

        this.deductionDetails = {
            ...this.deductionDetails,
            [fieldName]: fieldValue
        };
        this.calculateTotalDeduction(this.deductionDetails);

    }

    handleSaveDeduction(event) {
        this.isLoading = true;
        if (this.withIncident) {
            this.deductionDetails.incidentId = this.linkedIncident.Id;
            this.deductionDetails.endUser = this.linkedIncident.EndUserId;
            this.deductionDetails.depot = this.linkedIncident.DepotId;
            this.deductionDetails.dedType = this.linkedIncident.IncidentType;

        }
        
        this.checkValidation();
        if (this.allDataValid) {
            createDeduction({
                    deductionDetailsJson: JSON.stringify(this.deductionDetails),
                    mainContractorId: this.mainContractorId,
                    recordId: this.recordId
                })
                .then(result => {
                    if (result.error) {
                        this.showErrorToast('Error while creating an Deduction' + result.error);
                        this.isLoading = false;
                        this.isFooterDisable = false;
                        return;
                    }
                    this.insertedDedId = result.deductionId;
                    this.insertedDedName = result.deductionName;
                    if (this.uploadedImages.length > 0) {
                        this.uploadFiles();
                    } else {
                        this.isDeductionInputModalOpen = false;
                        this.isSuccessModalOpen = true;
                        this.isLoading = false;
                        //this.handleCloseModal(event);
                    }

                })
                .catch(error => {
                    console.error('Error while Creating an Deduction-->', error);
                    this.showErrorToast('Error while creating an Deduction' + error);
                    this.isSuccessModalOpen = false;
                    this.isFooterDisable = false;
                    this.isLoading = false;
                })
                .finally(() => {
                    this.isFooterDisable = false;
                });

        } else {
            this.isLoading = false;
        }
    }




    // Custom Methods ----------------------------------------------- //

    calculateTotalDeduction(details) {
        const deductionAmount = parseFloat(details.deductionAmount) || 0;
        const vatPercentage = details.vatAmount || 0;
        const isVatApplicable = details.isVatApplicable === true;
        const vatAmount = isVatApplicable ? (deductionAmount * vatPercentage) / 100 : 0;
        this.deductionDetails.totalDeduction = deductionAmount + vatAmount;
    }

    checkValidation() {
        const allInputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox')];
        let firstInvalidField = null;

        const allValid = allInputs.reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            const isValid = inputField.checkValidity();
            if (!isValid && !firstInvalidField) {
                firstInvalidField = inputField;
            }
            return validSoFar && isValid;
        }, true);

        if (allValid) {
            this.allDataValid = true;
            this.isFooterDisable = true;
            const childComp = this.template.querySelector('c-g-connect-evidence-upload');

            if (childComp) {
                const fileData = childComp.getEvidenceFiles();
                if (fileData) {
                    if (fileData.evidenceFiles.length > 0) {
                        this.uploadedImages = fileData.evidenceFiles;
                        this.isFileModuleError = false;
                    }
                } else {
                    this.isLoading = false;
                    console.error('No data returned from child component');
                }
            }

        } else {
            this.isLoading = false;
            this.isFooterDisable = false;
            if (firstInvalidField) {
                firstInvalidField.scrollIntoView({ behavior: 'smooth', block: 'center' });
                requestAnimationFrame(() => {
                    firstInvalidField.focus();
                });
            }
        }


    }

    getDepotPicklist(endUserId) {
        getAssocDepotWithAppEndUser({
                recordId: this.recordId,
                endUserId: endUserId
            })
            .then(data => {
                this.depot_options = data.map(item => ({
                    label: item.Name,
                    value: item.Depot__c
                }));
                if (this.withIncident) {
                    if (this.linkedIncident != null) {
                        const DepotName = this.depot_options.find(item => item.value === this.linkedIncident.DepotId)?.label || '';
                        this.linkedIncident = {
                            ...this.linkedIncident,
                            DepotName: DepotName
                        };
                        if (this.associateList != null && this.linkedIncident.EndUserId != null ) {
                            this.getMinPercentageAndAmount(this.linkedIncident.EndUserId);
                        }
                    }
                }
            })
            .catch(error => {
                console.error('Error loading end users:', error);
            });
    }

    getIncidentPicklist() {
        getIncidentList({
                aplicationId: this.recordId,
                mcAccountId: this.mainContractorId,
                endUserId: this.selectedEndUserId,
                depotId: this.selectedDepotId
            })
            .then(data => {
                this.incident_options = this.incident_options.concat(
                    data.map(item => ({
                        label: item.Name + ' - ' + item.Type__c,
                        value: item.Id
                    }))
                );
                this.allIncidentOptions = data.map(item => ({
                        label: item.Name + ' - ' + item.Type__c,
                        value: item.Id
                    }));
            })
            .catch(error => {
                console.error('Error loading Incidents:', error);
            });
    }

    getMinPercentageAndAmount(endUserId) {
        const matchedAssociate = this.associateList.find(item =>
            item.End_User__c === endUserId 
        );
        this.deductionDetails.repayPercentage = matchedAssociate ? matchedAssociate.Repayment_percentage__c : 0;
        this.deductionDetails.minAmtToRecover = matchedAssociate ? matchedAssociate.Amount_to_Recover__c : 0;
    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error'
        }));
    }

    showWarningToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Warning',
            message: message,
            variant: 'warning'
        }));
    }

    showSuccessToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success'
        }));
    }

    getLinkedIncidentDetails() {
        const EndUserName = this.endUser_options.find(item => item.value === this.linkedIncident.EndUserId)?.label || '';
        if (this.linkedIncident != null) {
            this.linkedIncident = {
                ...this.linkedIncident,
                EndUserName: EndUserName
            };
            this.getDepotPicklist(this.linkedIncident.EndUserId);
        }
        this.selectedDedType = this.linkedIncident.IncidentType;
    }

    checkSelectedIncidentAvaliable(selectedIncidentId){
        this.showIncidentWarnMsg = false;
        checkAvaliableIncident({
            accountId: this.accountId,
            mainContractorId: this.mainContractorId,
            selectedIncidentId: selectedIncidentId
        })
        .then(result => {
            if (result > 0) {
                //this.showWarningToast('This incident is already linked to a deduction. Proceed cautiously.');
                this.showIncidentWarnMsg = true;
            }
        })
        .catch(error => {
            console.error('Error checking available incident:', error);
        });
    }

    async uploadFiles() {
        this.totalFileSize = this.uploadedImages.length;
        this.uploadedFileCount = 0;
        if (this.uploadedImages.length > 0) {
            try {
                for (const file of this.uploadedImages) {
                    file.uploadSessionId = `${file.name}_${Date.now()}_${Math.random().toString(36).substring(2, 15)}`;
                    const formattedDate = new Date().toLocaleString('en-GB', {
                        hour12: false
                    }).replace(',', '').replace(/\//g, '-').replace(':', '-').replace(':', '-').replace(' ', '_') + '-' + new Date().getMilliseconds();
                    const fileName = 'Deduction_' + formattedDate;
                    if (file.isImage) {
                        await saveUplodededFiles({
                            parentId: this.insertedDedId,
                            fileName: fileName,
                            base64Data: file.base64Data,
                            contentType: file.fileType,
                            docType: file.docType
                        });
                    } else {
                        var fileresult = await this.uploadFileInChunks(file, this.insertedDedId);
                        if (fileresult == 'Error') {
                            this.showErrorToast('Error while uploading an Deduction files' + error.body.message);
                            this.isDeductionInputModalOpen = false;
                            this.isSuccessModalOpen = true;
                            this.isFooterDisable = false;
                            this.isLoading = false;
                        }
                    }
                    console.log(`Uploaded: ${file.name}`);
                    this.uploadedFileCount++;
                }
                if (this.uploadedFileCount == this.totalFileSize && this.errorInFileUpload == false) {
                    this.isDeductionInputModalOpen = false;
                    this.isSuccessModalOpen = true;
                    this.isFooterDisable = false;
                    this.isLoading = false;
                }

            } catch (error) {
                this.uploadedImages = [];
                console.error('Error in handleUpload:', error);
            }
        }
    }

    async uploadFileInChunks(file, parentId) {
        const CHUNK_SIZE = 750000;
        const uploadSessionId = `${file.name}_${Date.now()}`;
        let position = 0;
        const base64Data = file.base64Data;
        const totalLength = base64Data.length;
        let contentVersionId = null;

        try {
            while (position < totalLength) {
                const end = Math.min(position + CHUNK_SIZE, totalLength);
                const chunk = base64Data.substring(position, end);
                const isLastChunk = end >= totalLength;

                const result = await uploadChunkedFile({
                    fileName: file.name,
                    base64Data: chunk,
                    contentType: file.fileType,
                    docType: file.docType,
                    parentId: parentId,
                    uploadSessionId: uploadSessionId,
                    isLastChunk: isLastChunk,
                    contentVersionId: contentVersionId
                });

                if (result) {
                    contentVersionId = result;
                }

                position = end;
            }
            return 'Success';
        } catch (error) {
            console.error('Chunk Upload Error:', error);
            return 'Error';
        }

    }

}