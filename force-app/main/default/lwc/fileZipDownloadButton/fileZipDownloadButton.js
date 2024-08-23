import { LightningElement, api, track, wire } from 'lwc';
import getDocIdviaRecordId from '@salesforce/apex/ZipFileCreation.getDocIdviaRecordId';
import { NavigationMixin } from 'lightning/navigation';
import ORG_URL from '@salesforce/label/c.ORG_URL';

export default class FileZipDownloadButton extends LightningElement {


    @api recordId;
    @track fileIds = '';
    @track orgUrl = ORG_URL;
    @track fileList = [];
    @track filesaAvaliable = true;
   


    handleClick() {
        // Implement the logic to download files as a ZIP
        console.log('Download button clicked!');
        console.log('this.recordId-->', this.recordId);
         if(this.fileList != null) {
            console.log('fileList-->', this.fileList);
            let allFIleIds = '';
            this.filesaAvaliable = false;
            allFIleIds = this.fileList.join('/');
            let url = '/sfc/servlet.shepherd/document/download/' + allFIleIds +'?operationContext=S1'
            window.open(this.orgUrl + url);
        }
    }

    connectedCallback(){
        console.log('this.recordId-->', this.recordId);
        getDocIdviaRecordId({
            recordId: this.recordId
        }).then(result=>{
            console.log('result123-->', result);
            if( result.length > 0 ){
                this.filesaAvaliable = false;
                this.fileList = JSON.parse(JSON.stringify(result));
                console.log('fileList-->', this.fileList);
								console.log('this.filesaAvaliable-->', this.filesaAvaliable);
            
            }else{
                this.filesaAvaliable = true;
            }
            
        })
    }
}