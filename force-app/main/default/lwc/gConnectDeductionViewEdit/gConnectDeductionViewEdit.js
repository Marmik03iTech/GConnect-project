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
import getEvidenceViaIncidentId from '@salesforce/apex/IncidentController.getEvidenceViaIncidentId';
import getDriverandMCdata from '@salesforce/apex/IncidentController.getDriverAndMCdata';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';

import getStatusWiseVatPercentage from '@salesforce/apex/DeductionController.getStatusWiseVatPercentage';
import getAssociateDataByApplicationId from '@salesforce/apex/DeductionController.getAssociateDataByApplicationId';
import getIncidentList from '@salesforce/apex/DeductionController.getIncidentList';
import updateDeduction from '@salesforce/apex/DeductionController.updateDeduction';
import deleteExistingEvidenceDoc from '@salesforce/apex/IncidentController.deleteExistingEvidenceDoc';

import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';

export default class GConnectDeductionViewEdit extends LightningElement {


    @api recordId;
    @api contactId;
    @api deductionData;
    @api deductionId;
    @api isViewDeduction = false;
    @api isEditDeduction = false;

    @track evidenceUploadIcon = `${HEADER_ICONS}/HeaderIcons/EvidenceUpload.png`;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track successArrow = `${HEADER_ICONS}/HeaderIcons/SuccessArrow.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    @track status_options = [];
    @track dedType_options = [];
    @track endUser_options = [];
    @track depot_options = [];
    @track incident_options = [];
    @track statusWiseVATList = [];
    @track associateList = [];
    @track uploadedImages = [];
    @track evidenceList = [];

    @track driverName;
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

    @wire(getAssociateDataByApplicationId, {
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
        this.deductionDetails.deductionAmount = this.deductionData.Deduction_Amount__c;
        this.deductionDetails.isVatApplicable = this.deductionData.Is_VAT_Applicable__c;
        const style = document.createElement('style');
        this.loadEvidence();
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
        }
    }

    // Custom Events ----------------------------------------------- // 

    handleCloseModal(event) {
        const closeEvent = new CustomEvent('callclosevieweditmethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);
    }

    handleInputChange(event) {
        const fieldName = event.target.name;
        let fieldValue;
        if (event.target.type === 'checkbox') {
            fieldValue = event.target.checked;
        } else {
            fieldValue = event.target.value.trim();
        }

        if (fieldName === 'isVatApplicable') {
            if (fieldValue == true) {
                const vatAmountObj = this.statusWiseVATList.find(item => item.label === this.deductionData.Deduction_Type__c);
                this.deductionDetails.vatAmount = vatAmountObj.vat; //(vatAmount.value/100) * this.deductionDetails.amount;
                this.deductionData.VAT__c = vatAmountObj.vat;
                this.deductionData = {
                    ...this.deductionData,
                    VAT__c: vatAmountObj.vat
                };
            } else {
                this.deductionDetails.vatAmount = 0;
                this.deductionData = {
                    ...this.deductionData,
                    VAT__c: 0
                };
            }

        }

        this.deductionDetails = {
            ...this.deductionDetails,
            [fieldName]: fieldValue
        };
        this.calculateTotalDeduction(this.deductionDetails);

    }

    async handleUpdateDeduction(event) {
        this.isLoading = true;
        this.checkValidation();
        let visibleEvidenceList = this.evidenceList && this.evidenceList.length > 0 ? this.evidenceList.filter(item => item.isDelete === false) : [];
        const totalCountDocuments = (this.uploadedImages.length > 0 ? this.uploadedImages.length : 0) + (visibleEvidenceList.length > 0 ? visibleEvidenceList.length : 0);
        if (totalCountDocuments > 5) {
            this.showErrorToast('You can only upload up to 5 files.');
            this.isLoading = false;
            return;
        }
        

        if (this.allDataValid) {
            try {
                // updateDeduction({
                //         deductionId: this.deductionId,
                //         deductionUpdateData: JSON.stringify(this.deductionDetails)
                //     })
                //     .then(result => {
                //         if (result.error) {
                //             console.error('Error while Updating the Deduction ', error);
                //             this.showErrorToast('Error while Updating the Deduction: ' + error);
                //             return;
                //         }
                //         this.showSuccessToast('Deduction '+ this.deductionData.Name +' Updated Succesfully. ');
                //         this.isLoading = false;
                //         this.handleCloseModal(event);
                //     })
                //     .catch(e => {
                //         this.showErrorToast('Error while updating an Deduction' + e);
                //         this.isLoading = false;
                //     });
                console.log('JSON.stringify(this.evidenceList)-->', JSON.stringify(this.evidenceList));                
                // 2. Delete Existing Files
                await deleteExistingEvidenceDoc({
                    recordId: this.deductionId,
                    fileList: JSON.stringify(this.evidenceList)
                });

                // 3. Upload New Files
                console.log('this.uploadedImages-->', JSON.stringify(this.uploadedImages));                
                if (this.uploadedImages.length > 0) {
                    await this.uploadFiles(this.deductionId);
                } else {
                    this.handleCloseModal(event);
                    this.showSuccessToast('Deduction '+ this.deductionData.Name +' Updated Succesfully. ');
                    this.isLoading = false;
                }
            } catch (error) {
                console.error('Error in updateDeduction:', error);
                this.showErrorToast('Unexpected error: ' + error.body?.message || error.message);
                this.isLoading = false;
            }

        } else {
            this.isLoading = false;
        }
    }

    handleDeleteFile(event) {
        const { index, id } = event.detail;
        console.log('Delete requested for index:', index, 'and id:', id);
        // You can now remove it from your parent evidenceList
        let updatedEvidenceList = [...this.evidenceList];
        if (updatedEvidenceList[index]) {
            updatedEvidenceList[index].isDelete = true;
        }
        this.evidenceList = [...updatedEvidenceList];
    }




    // Custom Methods ----------------------------------------------- //

    calculateTotalDeduction(details) {
        const deductionAmount = parseFloat(details.deductionAmount) || 0;
        const vatPercentage = details.vatAmount || 0;
        const isVatApplicable = details.isVatApplicable === true;
        const vatAmount = isVatApplicable ? (deductionAmount * vatPercentage) / 100 : 0;
        this.deductionDetails.totalDeduction = deductionAmount + vatAmount;
        this.deductionData = {
            ...this.deductionData,
            Total_Amount__c: deductionAmount + vatAmount
        };
    }

    checkValidation() {
        const allValid = [...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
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
        }


    }

    getDepotPicklist() {
        getAssocDepotWithAppEndUser({
                recordId: this.recordId,
                endUserId: this.selectedEndUserId
            })
            .then(data => {
                this.depot_options = data.map(item => ({
                    label: item.Name,
                    value: item.Depot__c
                }));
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
            })
            .catch(error => {
                console.error('Error loading Incidents:', error);
            });
    }

    getMinPercentageAndAmount() {
        const matchedAssociate = this.associateList.find(item =>
            item.End_User__c === this.selectedEndUserId &&
            item.Depot__c === this.selectedDepotId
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

    showSuccessToast(message) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success'
        }));
    }

    async uploadFiles(deductionId) {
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
                    console.log('file.isImage-->', file.isImage);
                    console.log('deductionId-->', deductionId);
                    if (file.isImage) {
                        await saveUplodededFiles({
                            parentId: deductionId,
                            fileName: fileName,
                            base64Data: file.base64Data,
                            contentType: file.fileType,
                            docType: file.docType
                        });
                    } else {
                        var fileresult = await this.uploadFileInChunks(file, deductionId);
                        if (fileresult == 'Error') {
                            this.showErrorToast('Error while uploading an Deduction files' + error.body.message);
                            this.isEditDeduction = false;
                            this.showSuccessToast('Deduction Updated Succesfully. ');
                            this.isFooterDisable = false;
                            this.isLoading = false;
                        }
                    }
                    console.log(`Uploaded: ${file.name}`);
                    this.uploadedFileCount++;
                }
                if (this.uploadedFileCount == this.totalFileSize && this.errorInFileUpload == false) {
                    this.isEditDeduction = false;
                    this.showSuccessToast('Deduction Updated Succesfully. ');
                    this.isFooterDisable = false;
                    this.isLoading = false;
                }

            } catch (error) {
                this.uploadedImages = [];
                console.error('Error in handleUpload:', error);
            }
        }
        this.handleCloseModal(event);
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

            return 'Success'; // or just `return;` if you don't want to explicitly return a promise
        } catch (error) {
            console.error('Chunk Upload Error:', error);
            return 'Error'; // or just `throw error;`
        }

    }

    loadEvidence() {
        this.evidenceList = [];
        getEvidenceViaIncidentId({
                incidentId: this.deductionId,
                docType: 'Deduction'
            })
            .then(data => {
                if (data != null) {
                    this.evidenceList = data.map(item => ({
                        ...item,
                        isDelete: false
                    }));
                }

            })
            .catch(error => {
                console.error('Error in getting Evidence Images:', error);
            });
    }

}