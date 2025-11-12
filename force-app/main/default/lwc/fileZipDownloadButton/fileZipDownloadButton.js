import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getDocDataviaRecordId from '@salesforce/apex/FileZipDownloadButtonController.getDocDataviaRecordId';
import generateComplianceBundle from '@salesforce/apex/FileZipDownloadButtonController.generateComplianceBundle';
import deleteSpecificDocuments from '@salesforce/apex/FileZipDownloadButtonController.deleteSpecificDocuments';
import saveUplodededDocs from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';

import ORG_URL from '@salesforce/label/c.MC_Site_URL';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

export default class FileZipDownloadButton extends LightningElement {


    @api recordId;
    @track fileIds = '';
    @track orgUrl = ORG_URL;
    @track fileList = [];
    @track fileIdsList = [];
    @track filesAvaliable = true;
    @track showSpinner = false;

    @track fileDownloadIcon = `${HEADER_ICONS}/HeaderIcons/Download.png`;
    @track filesinzip = [];

    @track evidenceFiles = [];
    @track selectedEvidenceFiles = [];
		@track uploadedFileCount = 0;
		@track totalFileSize = 0;
		@track errorInFileUpload = false;

    MAX_FILE_SIZE = 5 * 1024 * 1024; 
    PDF_MAX_FILE_SIZE = 4 * 1024 * 1024; 
    RESIZE_FILE_SIZE = 3 * 1024 * 1024;
    MAX_FILE_COUNT = 5;  

    @track fileCounter = 0; 

    connectedCallback() {
        this.getRelatedDocument();   
        const style = document.createElement('style');
        style.innerText = `
                
                    .zipButton button{
                         background-color: var(--color-secondary) !important;
                         border:0;
                         font-family: var(--color-font-primary);
                         padding: 1px 21px;
                        
                    }
                         .zipButton button:hover{
                         transform:unset !important;
                        
                    }
                   
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100); 
    }

     handleClick() {
       
        this.showSpinner = true;
        generateComplianceBundle({ recordId: this.recordId })
        .then(result => {
            if (result && result.length > 0) {
                this.fileIdsList = result;
                let allFileIds = this.fileIdsList.join('/');
                let downloadUrl = this.orgUrl + '/sfc/servlet.shepherd/document/download/' + allFileIds + '?operationContext=S1';
                //console.log('downloadUrl-->', downloadUrl);
                window.open(downloadUrl);
                
                this.filesAvaliable = false;
                
            } else {
                alert('No files available to download.');
                this.filesAvaliable = true;
            }
            deleteSpecificDocuments({ recordId: this.recordId })
            .then(result => {
              //console.log('result'+result)
           })
        })
        .finally(() => {
            this.showSpinner = false;
        });
    }

    getRelatedDocument(){
        getDocDataviaRecordId({     
            recordId: this.recordId
        }).then(result => {
            
            if (result.length > 0) {
                this.filesAvaliable = false;
                this.fileList = JSON.parse(JSON.stringify(result));
                for (var i = 0; i < this.fileList.length; i++) {
                    this.fileIdsList.push(this.fileList[i].ContentDocumentId);
                    this.fileList[i].rowIndex = i + 1;

                    let fileSize = this.fileList[i].ContentDocument.ContentSize;
                    this.fileList[i].fileSize = this.calculateFileSize(fileSize);

                    let createdDate = new Date(this.fileList[i].ContentDocument.CreatedDate);
                    this.fileList[i].createdDate = createdDate.toLocaleDateString('en-GB');
                }

            } else {
                this.filesAvaliable = true;
            }
        })
    }
   

   

    calculateFileSize(fileSize) {
        if (fileSize >= 1048576) {
            return (fileSize / (1024 * 1024)).toFixed(2) + ' MB';
        }
        else if (fileSize >= 1024) {
            return (fileSize / 1024).toFixed(2) + ' KB';
        }
        else {
            return fileSize + ' Bytes';
        }
    }

    handleDownloadDoc(event) {

        let docId = event.target.dataset.docId;
        let url = '/sfc/servlet.shepherd/document/download/' + docId + '?operationContext=S1'
        window.open(this.orgUrl + url);
    }


    handleFileUploadChange(event){
        
				this.uploadedFileCount = 0;
				this.totalFileSize = 0;
				this.errorInFileUpload = false;
				
        const selectedFiles = Array.from(event.target.files); 
        //console.log('selectedFiles-->', selectedFiles.length);
        if (selectedFiles.length === 0) return;
				
				this.totalFileSize = selectedFiles.length;
        
        if(this.evidenceFiles.length > 0){
            this.fileCounter = this.evidenceFiles.length;
        }else{
            this.fileCounter = 0;
        }
        this.showSpinner = true;
        selectedFiles.forEach(file => {
            
            const fileReader = new FileReader();
            fileReader.onload = () => {

                const base64Data = fileReader.result.split(',')[1];
                const isImage = file.type.startsWith('image/');
                
                if (isImage) {
                    if (file.size <= this.MAX_FILE_SIZE) {
                        if (file.size > this.RESIZE_FILE_SIZE) {
                            this.resizeImage(file, base64Data)
                            .then((resizedBase64) => {
                                var fileObj = this.createEvidenceObject(file, resizedBase64, true);
                                this.saveUplodededFiles(fileObj);
                                
                            })
                            .catch(() => {
                                this.showToast('Error', 'Failed to resize the image.', 'error');
                            });
                        }else{
                            var fileObj = this.createEvidenceObject(file, base64Data, true);
														this.saveUplodededFiles(fileObj);
                            //this.saveUplodededFiles();
                            
                        }
                    }else{
                        this.showToast('Error', 'File size must be under 5 MB size.', 'error');
												this.uploadedFileCount++;
                    }
                }else{
                    if (file.size <= this.PDF_MAX_FILE_SIZE) {
                        var fileObj = this.createEvidenceObject(file, base64Data, false);
                        this.saveUplodededFiles(fileObj);
                    }else{
                        this.showToast('Error', 'File size must be under 4 MB size.', 'error');
												this.uploadedFileCount++;
                    }
                    
                }
            };
            fileReader.readAsDataURL(file);
            
        });
        
        /*setTimeout(() => {
            console.log('this.evidenceFiles --->',JSON.stringify(this.evidenceFiles));
            console.log('this.evidenceFiles Len--->',this.evidenceFiles.length);
            this.saveUplodededFiles();
            console.log('Timer stopped');
        }, 2000);*/
        
        
        
    }

    async saveUplodededFiles(file){
        

				try {
						

						if (file.isImage) {
								await saveUplodededDocs({ parentId: this.recordId, fileName: file.name, base64Data: file.base64Data, contentType: file.fileType, docType: file.docType });
						}else{
								var fileresult = await this.uploadFileInChunks(file, this.recordId);
								if(fileresult == 'Error'){
										this.errorInFileUpload = true;
										this.showSpinner = false;
										this.showToast('Error', 'Error in file upload', 'error');
										this.getRelatedDocument();  
										this.evidenceFiles = [];
								}
						}
						this.uploadedFileCount++;
						
						if(this.uploadedFileCount == this.totalFileSize && this.errorInFileUpload == false) {
								
								this.showSpinner = false;
								this.showToast('Success', 'Files Uploaded Successfully', 'success');
								this.getRelatedDocument();  
								this.evidenceFiles = [];
						}

				} catch (error) {
						this.showSpinner = false;
						this.uploadedImages = [];
						console.error('Error in handleUpload:', error);
				}

    }
    

    createEvidenceObject(file, base64Data, isImage) {
        
        let contentType;
        this.fileCounter++;  
   
        if(isImage){
            contentType = file.type.replace('image/', '');
        }else{
            contentType = file.type.replace('application/', '');
        }
       
        const fileObj = {
            id: Date.now(),
            name: file.name,  
            base64Data: base64Data,
            contentType: file.type,
            isImage: isImage,
            docType: 'DSP Upload',
            imageSource: 'UPLOAD',
            fileType: contentType,
            preview: isImage ? `data:${file.type};base64,${base64Data}` : null
        };

        this.evidenceFiles = [...this.evidenceFiles, fileObj];
				
				return fileObj;
        
    }

    resizeImage(file, base64Data) {
        return new Promise((resolve, reject) => {
            const img = new Image();
            img.src = `data:${file.type};base64,${base64Data}`;
            
            
            img.onload = () => {
                const canvas = document.createElement('canvas');
                const ctx = canvas.getContext('2d');
                const targetSize = this.RESIZE_FILE_SIZE // Target size: 3 MB
                let quality = 0.9; // Start with 90% quality
                let resizedBase64 = '';
                let sizeInBytes = 0;
    
                // Set canvas size based on original image dimensions
                canvas.width = img.width;
                canvas.height = img.height;
    
                // Draw image to canvas
                ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
    
                // Convert PNG to JPG if needed
                let outputFormat = 'image/jpeg';  // Default output as JPG
                if (file.type === 'image/png') {
                    // Draw the image on canvas and convert to JPG
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                } else {
                    // Keep the original type 
                    outputFormat = file.type;
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                }
    
                // Get approximate size in bytes
                sizeInBytes = Math.floor((resizedBase64.length * 3) / 4);
    
                // Use a loop to adjust quality for target size
                while (sizeInBytes > targetSize && quality > 0) {
                    quality -= 0.05; // Reduce quality by 5% per iteration
                    resizedBase64 = canvas.toDataURL(outputFormat, quality).split(',')[1];
                    sizeInBytes = Math.floor((resizedBase64.length * 3) / 4); // Recalculate size
                }
    
                // Check if final size is within limits
                if (sizeInBytes <= targetSize) {
                    resolve(resizedBase64);
                } else {
                    reject(new Error('Unable to compress to desired size'));
                }
            };
    
            img.onerror = (error) => reject(error);
        });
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


    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }


}